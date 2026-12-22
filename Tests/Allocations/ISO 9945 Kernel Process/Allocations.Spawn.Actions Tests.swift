#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Process
    import Testing
    extension Allocations {
        @Test
        func `file actions allocate the handle they own`() {
            Self.record("ISO.`9945`.Kernel.Process.Spawn.Actions.init()", expected: 1) {
                Benchmark.consume((try? ISO.`9945`.Kernel.Process.Spawn.Actions()) != nil)
            }
        }
    }
#endif
