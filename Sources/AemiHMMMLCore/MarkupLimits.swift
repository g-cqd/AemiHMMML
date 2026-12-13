internal import AemiKernel
internal import Contracts

/// Every figure an input could make large, with a safe default (ADR-0004). A parse that would pass one stops with
/// ``Diagnostic/Code/limitExceeded``, naming the limit, never with a document silently cut short.
///
/// The figures are hypotheses to be revised by measurement on real documents, as in AemiMermaid's `MermaidLimits`; each format adds a test
/// that passes each limit it enforces.
public struct MarkupLimits: Sendable, Hashable {
    /// The largest source a tape can address: its slots hold byte offsets in 32 bits (`AemiKernel.TapeSlot`).
    public static let addressableBytes = TapeSlot.maxLow

    /// Source bytes; clamped to ``addressableBytes``.
    public var documentBytes: Int {
        didSet { documentBytes = Self.clampBytes(documentBytes, to: Self.addressableBytes) }
    }
    /// Nested collections. The parsers and the walks over a document keep explicit stacks, so the limit protects what consumers do with
    /// a tree, not the parser's stack. One thing it does bound: freeing an owned tree (`TOMLTree`, AemiJSON's `JSONValue`) nested this
    /// deep, which Swift does recursively; that held at 1,000 levels on a test thread in a debug build and failed by 2,000 (ADR-0011),
    /// so raise this past the default with care.
    public var depth: Int
    /// Bytes of one scalar after its escapes and folding are applied.
    public var scalarBytes: Int
    /// YAML aliases in one document.
    public var aliases: Int
    /// Nodes an alias may stand for, summed over the document: the bound on "billion laughs", where a few aliases of aliases name an
    /// exponential number of nodes.
    public var aliasExpansion: Int
    /// Documents in one YAML stream.
    public var documents: Int
    /// Characters of an implicit YAML key. YAML 1.2.2 restricts implicit keys to one line and 1024 Unicode characters; the parser enforces
    /// the figure rather than tolerating longer keys, so its look-ahead is bounded.
    public var implicitKeyLength: Int
    /// Diagnostics kept by a recovering parse (``Diagnostics/capacity``).
    public var diagnostics: Int

    public init(
        documentBytes: Int = 64 << 20,
        depth: Int = 512,
        scalarBytes: Int = 16 << 20,
        aliases: Int = 10_000,
        aliasExpansion: Int = 1_000_000,
        documents: Int = 10_000,
        implicitKeyLength: Int = 1024,
        diagnostics: Int = 100
    ) {
        self.documentBytes = Self.clampBytes(documentBytes, to: Self.addressableBytes)
        self.depth = Self.clampNonNegative(depth)
        self.scalarBytes = Self.clampNonNegative(scalarBytes)
        self.aliases = Self.clampNonNegative(aliases)
        self.aliasExpansion = Self.clampNonNegative(aliasExpansion)
        self.documents = Self.clampNonNegative(documents)
        self.implicitKeyLength = Self.clampNonNegative(implicitKeyLength)
        self.diagnostics = Self.clampNonNegative(diagnostics)
    }

    /// For sources nobody vouches for: smaller than ``default`` in every figure but the spec's own (``implicitKeyLength``).
    public static let untrusted = Self(
        documentBytes: 4 << 20,
        depth: 64,
        scalarBytes: 1 << 20,
        aliases: 100,
        aliasExpansion: 10_000,
        documents: 100,
        diagnostics: 32
    )

    /// For configuration files, front matter and manifests, which are seldom larger than a few hundred kilobytes.
    public static let `default` = Self()

    /// Clamps a byte count into `0 ... ceiling` without underflow or overflow.
    @Proof(.realizes, .smt2("clampBytes"))
    @Spec(
        requires: ["ceiling >= 0"],
        ensures: ["result >= 0", "result <= ceiling"]
    )
    public static func clampBytes(_ value: Int, to ceiling: Int) -> Int {
        if value < 0 { return 0 }
        if value > ceiling { return ceiling }
        return value
    }

    /// Clamps a limit value to be non-negative.
    @Proof(.realizes, .smt2("clampNonNegative"))
    @Spec(ensures: ["result >= 0"])
    public static func clampNonNegative(_ value: Int) -> Int {
        value < 0 ? 0 : value
    }

    /// Checks whether expanding `addition` alias nodes on top of `current` stays within `limit` without overflow (billion-laughs defense).
    @Proof(.realizes, .smt2("isWithinAliasExpansion"))
    @Spec(
        requires: [
            "current >= 0", "current <= 1_000_000_000", "addition >= 0", "addition <= 1_000_000_000", "limit >= 0"
        ],
        ensures: ["implies(result, current + addition <= limit)"]
    )
    public static func isWithinAliasExpansion(current: Int, addition: Int, limit: Int) -> Bool {
        current + addition <= limit
    }

    /// Checks whether combined block and flow container nesting stays within `limit` without overflow.
    @Proof(.realizes, .smt2("isWithinNestingDepth"))
    @Spec(
        requires: [
            "blockDepth >= 0 && blockDepth <= 1_000_000", "flowDepth >= 0 && flowDepth <= 1_000_000", "limit >= 0"
        ],
        ensures: ["implies(result, blockDepth + flowDepth <= limit)"]
    )
    public static func isWithinNestingDepth(blockDepth: Int, flowDepth: Int, limit: Int) -> Bool {
        blockDepth + flowDepth <= limit
    }
}
