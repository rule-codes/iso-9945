#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Socket_Address
    import Testing
    extension Allocations {
        #if os(Linux)
            @Test
            func `an address list is allocated by the C library`() {
                Self.record("ISO.`9945`.Kernel.Socket.Address.Info.List.get(node:service:hints:)", expected: 3) {
                    do {
                        _ = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(node: .init("127.0.0.1"))
                        Benchmark.consume(true)
                    } catch {
                        Issue.record("the counted call threw")
                    }
                }
            }
        #endif
    }
#endif
