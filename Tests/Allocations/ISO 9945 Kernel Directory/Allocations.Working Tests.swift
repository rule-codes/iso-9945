#if Directory && (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Directory
    import Testing

    extension Allocations {

        @Test
        func `the bytes of the working directory allocate nothing`() {
            Self.record("ISO.`9945`.Kernel.Directory.Working.withCurrentBytes(_:)", expected: 0) {
                do throws(ISO.`9945`.Kernel.Directory.Working.Error) {
                    Benchmark.consume(try ISO.`9945`.Kernel.Directory.Working.withCurrentBytes { $0.count })
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
