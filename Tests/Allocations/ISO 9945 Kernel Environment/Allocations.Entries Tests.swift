#if Environment && (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Environment
    import Testing

    extension Allocations {

        @Test
        func `walking the environment allocates nothing`() {
            Self.record("ISO.`9945`.Kernel.Environment.Entries.next()", expected: 0) {
                var entries = ISO.`9945`.Kernel.Environment.entries()
                var length = 0
                while let entry = entries.next() { length += entry.valueLength }
                Benchmark.consume(length)
            }
        }
    }
#endif
