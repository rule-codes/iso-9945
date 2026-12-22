#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_System
    import Testing
    extension Allocations {
        @Test
        func `the system's name holds four strings`() {
            Self.record("ISO.`9945`.Kernel.Name.current", expected: 4) {
                Benchmark.consume(ISO.`9945`.Kernel.Name.current)
            }
        }
    }
#endif
