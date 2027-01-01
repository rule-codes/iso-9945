#if Terminal
    import ISO_9945_Kernel_Terminal
    import Terminal
    import Standard_Library_Extensions_Test_Support
    import Testing

    import ISO_9945_C_Library

    enum `Terminal.Stream.Write.Unblock Tests` {}

    extension `Terminal.Stream.Write.Unblock Tests` {
        @Suite(.hang)
        struct Integration {}
    }

    extension `Terminal.Stream.Write.Unblock Tests`.Integration {

        #if os(macOS) || os(Linux)
            @Test
            func `a write to an unblocked stream whose reader does not read throws instead of waiting`() async {
                await #expect(processExitsWith: .success) {
                    var ends: [Int32] = [0, 0]
                    try #require(unsafe pipe(&ends) == 0)
                    try #require(dup2(ends[1], 0) == 0)

                    try Terminal.Stream.stdin.write.unblock()

                    let line = [Byte](utf8: Swift.String(repeating: ".", count: 1023) + "\n")
                    var written = 0
                    var refused: ISO.`9945`.Kernel.IO.Write.Error?
                    while refused == nil && written < 1024 {
                        do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                            try Terminal.Stream.stdin.write(line)
                            written += 1
                        } catch {
                            refused = error
                        }
                    }

                    #expect(refused == .blocking(.wouldBlock))
                    #expect(written > 0)
                }
            }
        #endif
    }
#endif
