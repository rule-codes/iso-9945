#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Working.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.Directory.Working.Error

        @Test
        func `each case says what went wrong`() {
            let cause = Error::Error(code: .posix(EMFILE))
            #expect(Failure.path(.loop).description == "working directory: \(Path.Resolution.Error.loop)")
            #expect(Failure.platform(cause).description == "working directory: \(cause)")
            #expect(Failure.invalidBuffer.description == "working directory: caller-supplied buffer is empty")
        }
    }
#endif
