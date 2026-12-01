internal import AemiKernel
internal import AemiKernels

extension TOMLWriter.Output {
    /// A key, bare when it is non-empty and only `A-Za-z0-9_-` (TOML 1.1 §Keys), quoted otherwise.
    static func key(_ key: String, into sink: inout ByteSink) {
        let utf8 = key.utf8
        if !utf8.isEmpty, utf8.allSatisfy(isBareKeyByte) {
            let copied: Bool =
                utf8.withContiguousStorageIfAvailable { buf in
                    unsafe sink.append(buf)
                    return true
                } ?? false
            if !copied { for b in utf8 { sink.append(b) } }
        } else {
            string(key, into: &sink)
        }
    }

    /// A basic string. Only the escapes of TOML 1.0 are used (`\e` and `\xHH` are 1.1's), so both
    /// versions read it: the quote and the backslash, the five short control escapes, and `\u00XX`
    /// for the other controls and DEL, which TOML forbids raw.
    /// Uses `AemiKernels.copyUntilControlOrAny` (fused NEON/AVX2/SSE2 scan-and-copy) for runs >= 16B.
    static func string(_ text: String, into sink: inout ByteSink) {
        sink.append(0x22)
        let handled: Bool =
            text.utf8.withContiguousStorageIfAvailable { utf8 in
                unsafe appendEscapedUTF8(utf8, into: &sink)
                return true
            } ?? false
        if !handled {
            var copy = text
            copy.withUTF8 { utf8 in unsafe appendEscapedUTF8(utf8, into: &sink) }
        }
        sink.append(0x22)
    }

    private static func appendEscapedUTF8(_ utf8: UnsafeBufferPointer<UInt8>, into sink: inout ByteSink) {
        guard let base = utf8.baseAddress, !utf8.isEmpty else { return }
        let n = utf8.count
        sink.reserveAdditional(n &+ 1)
        var i = 0
        while i < n {
            let remaining = n &- i
            if remaining >= 16 {
                var copied = 0
                unsafe sink.appendWriting(maxCount: remaining) { dst in
                    copied = unsafe AemiKernels.copyUntilControlOrAny(
                        dst: dst,
                        src: base + i,
                        count: remaining,
                        0x22,
                        0x5C,
                        0x7F,
                        0x22,
                        0x22
                    )
                    return copied
                }
                i &+= copied
                if i == n { return }
            } else {
                let runStart = i
                while i < n {
                    let b = unsafe base[i]
                    if b < 0x20 || b == 0x22 || b == 0x5C || b == 0x7F { break }
                    i &+= 1
                }
                if i > runStart { unsafe sink.append(bytes: base + runStart, count: i &- runStart) }
                if i == n { return }
            }
            appendEscapedByte(unsafe base[i], into: &sink)
            i &+= 1
        }
    }

    private static func appendEscapedByte(_ byte: UInt8, into sink: inout ByteSink) {
        switch byte {
            case 0x22: sink.append(0x5C, 0x22)
            case 0x5C: sink.append(0x5C, 0x5C)
            case 0x08: sink.append(0x5C, 0x62)
            case 0x09: sink.append(0x5C, 0x74)
            case 0x0A: sink.append(0x5C, 0x6E)
            case 0x0C: sink.append(0x5C, 0x66)
            case 0x0D: sink.append(0x5C, 0x72)
            default:
                unsafe sink.appendWriting(maxCount: 6) { out in
                    unsafe out[0] = 0x5C
                    unsafe out[1] = 0x75
                    unsafe out[2] = 0x30
                    unsafe out[3] = 0x30
                    unsafe out[4] = Hex.upperDigit(byte >> 4)
                    unsafe out[5] = Hex.upperDigit(byte & 0x0F)
                    return 6
                }
        }
    }

    /// Decimal digits via `AemiKernel.DecimalFormat` (2-digit lookup table, zero CoW).
    static func integer(_ number: Int64, into sink: inout ByteSink) {
        DecimalFormat.appendInteger(number, to: &sink)
    }

    /// The shortest decimal that reads back to the same `Double` (Schubfach `DecimalFloat.shortestDouble`),
    /// written in place into `sink`; `inf`, `-inf` and `nan` as TOML spells them. Positional from
    /// 1e-5 to below 1e16, with `.0` where the digits would otherwise read as an integer; an
    /// exponent outside that range (without zero-padding the exponent, preserving TOML canonical output).
    static func float(_ number: Double, into sink: inout ByteSink) {
        guard number.isFinite else {
            if number.isNaN {
                sink.append("nan" as StaticString)
            } else if number < 0 {
                sink.append("-inf" as StaticString)
            } else {
                sink.append("inf" as StaticString)
            }
            return
        }
        let (negative, significand, exponent) = DecimalFloat.shortestDouble(number)
        if negative { sink.append(0x2D) }
        guard significand != 0 else {
            sink.append("0.0" as StaticString)
            return
        }
        unsafe sink.appendWriting(maxCount: 32) { out in
            unsafe writeTOMLFloatDigits(significand: significand, exponent: exponent, to: out)
        }
    }

    @unsafe
    private static func writeTOMLFloatDigits(
        significand: UInt64,
        exponent: Int,
        to out: UnsafeMutablePointer<UInt8>
    ) -> Int {
        // Stage digits at `out + 12` (12 + 20 = 32): zero temporary allocation, zero output shift.
        let d = unsafe out + 12
        let digits = unsafe DecimalFormat.writeUInt64(significand, to: d)
        let point = digits &+ exponent
        if point > 16 || point <= -5 {
            unsafe out[0] = d[0]
            var w = 1
            if digits > 1 {
                unsafe out[1] = 0x2E
                for x in 1 ..< digits { unsafe out[1 &+ x] = d[x] }
                w = digits &+ 1
            }
            unsafe out[w] = 0x65
            let power = point &- 1
            unsafe out[w &+ 1] = power < 0 ? 0x2D : 0x2B
            w &+= 2
            let expLen = unsafe DecimalFormat.writeUInt64(UInt64(power.magnitude), to: out + w)
            return w &+ expLen
        }
        if point <= 0 {
            unsafe out[0] = 0x30
            unsafe out[1] = 0x2E
            let zeros = -point
            for z in 0 ..< zeros { unsafe out[2 &+ z] = 0x30 }
            let w = 2 &+ zeros
            for x in 0 ..< digits { unsafe out[w &+ x] = d[x] }
            return w &+ digits
        }
        if point >= digits {
            for x in 0 ..< digits { unsafe out[x] = d[x] }
            let zeros = point &- digits
            for z in 0 ..< zeros { unsafe out[digits &+ z] = 0x30 }
            let w = digits &+ zeros
            unsafe out[w] = 0x2E
            unsafe out[w &+ 1] = 0x30
            return w &+ 2
        }
        for x in 0 ..< point { unsafe out[x] = d[x] }
        unsafe out[point] = 0x2E
        let frac = digits &- point
        for x in 0 ..< frac { unsafe out[point &+ 1 &+ x] = d[point &+ x] }
        return digits &+ 1
    }

    private static func isBareKeyByte(_ byte: UInt8) -> Bool {
        switch byte {
            case 0x30 ... 0x39, 0x41 ... 0x5A, 0x61 ... 0x7A, 0x5F, 0x2D: true
            default: false
        }
    }
}
