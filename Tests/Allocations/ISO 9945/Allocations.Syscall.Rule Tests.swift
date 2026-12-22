#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import Testing
    extension Allocations {
        @Test
        func `a rule that holds a value allocates its closure context once`() {
            Self.record("ISO.`9945`.Kernel.Syscall.Rule.equals(_:)", expected: 1) {
                Benchmark.consume(ISO.`9945`.Kernel.Syscall.Rule<Swift.Int>.equals(1))
            }
            Self.record("ISO.`9945`.Kernel.Syscall.Rule.not(_:)", expected: 1) {
                Benchmark.consume(ISO.`9945`.Kernel.Syscall.Rule<Swift.Int>.not(1))
            }
        }
    }
#endif
