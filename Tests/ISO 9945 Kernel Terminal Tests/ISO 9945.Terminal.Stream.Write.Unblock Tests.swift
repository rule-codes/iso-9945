#if Terminal
    import ISO_9945_Kernel_Terminal
    import Terminal
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    enum `Terminal.Stream.Write.Unblock Tests` {}

    extension `Terminal.Stream.Write.Unblock Tests` {
        @Suite(.serialized, .timeLimit(.minutes(1)))
        struct Integration {}
    }

    extension `Terminal.Stream.Write.Unblock Tests`.Integration {

        @Test
        func `a write to an unblocked stream whose reader does not read throws instead of waiting`() throws {
            var ends: [Int32] = [0, 0]
            try #require(unsafe pipe(&ends) == 0)
            let saved = dup(0)
            try #require(saved >= 0 && dup2(ends[1], 0) == 0)
            defer {
                _ = dup2(saved, 0)
                _ = close(saved)
                _ = close(ends[0])
                _ = close(ends[1])
            }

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
