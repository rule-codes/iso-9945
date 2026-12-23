#if (os(macOS) || os(Linux)) && !DEBUG && UtilitySyntax
    import Benchmark
    import ISO_9945_Utility_Syntax
    import Testing

    extension Allocations {
        @Test
        func `Utility syntax token`() throws {
            let start: Text.Position = 0
            let end: Text.Position = 2
            let range = try Text.Range(start: start, end: end)
            Self.record("ISO.`9945`.UtilitySyntax.Token.init(kind:range:)", expected: 0) {
                Benchmark.consume(ISO.`9945`.UtilitySyntax.Token(kind: .endOfOptions, range: range))
            }
        }
    }
#endif
