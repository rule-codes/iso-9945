#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Thread
    import Testing

    extension Allocations {
        #if os(Linux)
            @Test
            func `a thread boxes its body once, and pthread allocates the rest`() {
                Self.record("ISO.`9945`.Kernel.Thread.create(_:_:)", expected: 2) {
                    do throws(ISO.`9945`.Kernel.Thread.Error) {
                        let handle = try ISO.`9945`.Kernel.Thread.create {}
                        try handle.join()
                    } catch {
                        Issue.record(error)
                    }
                }
            }
        #endif
    }
#endif
