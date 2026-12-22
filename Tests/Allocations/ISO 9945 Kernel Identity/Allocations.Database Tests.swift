#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Identity
    import Testing

    extension Allocations {
        #if os(Linux)
            @Test
            func `a database lookup allocates only inside the C library`() {
                Self.record("ISO.`9945`.Kernel.Group.Database.find(name:)", expected: 2) {
                    Benchmark.consume(try? ISO.`9945`.Kernel.Group.Database.find(name: "root"))
                }
                Self.record("ISO.`9945`.Kernel.User.Database.find(name:)", expected: 2) {
                    Benchmark.consume(try? ISO.`9945`.Kernel.User.Database.find(name: "root"))
                }
            }
        #endif
    }
#endif
