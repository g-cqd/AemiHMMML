public import AemiTOML
public import AemiYAML

/// Protocol shared by `TOMLDecoder` and `YAMLDecoder` to expose `RawSpan` decoding without duplication.
public protocol HMMMLSpanDecoder {
    func decode<T: Decodable>(_ type: T.Type, from bytes: [UInt8]) throws -> T
}

extension HMMMLSpanDecoder {
    /// Decodes a `Decodable` value from a borrowed `RawSpan` of UTF-8 bytes (macOS 15+ safe).
    public func decode<T: Decodable>(_ type: T.Type, from span: RawSpan) throws -> T {
        // SAFETY: `raw` is valid for the synchronous scope of `withUnsafeBytes` and copied into an owned Array.
        let bytes = span.withUnsafeBytes { raw in unsafe Array(raw) }
        return try decode(type, from: bytes)
    }
}

/// Protocol shared by `TOMLEncoder` and `YAMLEncoder` to expose `RawSpan` encoding without duplication.
public protocol HMMMLSpanEncoder {
    func encode(_ value: some Encodable) throws -> [UInt8]
}

extension HMMMLSpanEncoder {
    /// Encodes `value` and hands the resulting UTF-8 bytes to `body` as a borrowed `RawSpan` (macOS 15+ safe).
    public func encode<T: Encodable, R>(_ value: T, into body: (RawSpan) throws -> R) throws -> R {
        let bytes = try encode(value)
        return try bytes.withUnsafeBytes { raw in
            // SAFETY: `raw` is borrowed for the synchronous scope of `body`.
            try unsafe body(RawSpan(_unsafeBytes: raw))
        }
    }
}

extension TOMLDecoder: HMMMLSpanDecoder {}
extension YAMLDecoder: HMMMLSpanDecoder {}
extension TOMLEncoder: HMMMLSpanEncoder {}
extension YAMLEncoder: HMMMLSpanEncoder {}
