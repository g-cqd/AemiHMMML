import AemiHMMML
import AemiHMMMLCore
import Testing

@Suite("AemiHMMML RawSpan coding")
struct HMMMLRawSpanCodingTests {
    private struct ServiceConfig: Codable, Equatable {
        let host: String
        let port: Int
        let tls: Bool
    }

    @Test func `TOML encoder and decoder round-trip via RawSpan and reject malformed input`() throws {
        let sample = ServiceConfig(host: "127.0.0.1", port: 8080, tls: true)
        let decoded = try TOMLEncoder()
            .encode(sample) { (span: RawSpan) throws -> ServiceConfig in
                #expect(span.byteCount > 0)
                return try TOMLDecoder().decode(ServiceConfig.self, from: span)
            }
        #expect(decoded == sample)

        let bad = Array("host = \"unterminated\n".utf8)
        _ = bad.withUnsafeBytes { raw in
            #expect(throws: Diagnostic.self) {
                _ = try unsafe TOMLDecoder().decode(ServiceConfig.self, from: RawSpan(_unsafeBytes: raw))
            }
        }
    }

    @Test func `YAML encoder and decoder round-trip via RawSpan and reject malformed input`() throws {
        let sample = ServiceConfig(host: "edge.local", port: 443, tls: false)
        let decoded = try YAMLEncoder()
            .encode(sample) { (span: RawSpan) throws -> ServiceConfig in
                #expect(span.byteCount > 0)
                return try YAMLDecoder().decode(ServiceConfig.self, from: span)
            }
        #expect(decoded == sample)

        let bad = Array("items: [1, 2\n".utf8)
        _ = bad.withUnsafeBytes { raw in
            #expect(throws: Diagnostic.self) {
                _ = try unsafe YAMLDecoder().decode([String: [Int]].self, from: RawSpan(_unsafeBytes: raw))
            }
        }
    }
}
