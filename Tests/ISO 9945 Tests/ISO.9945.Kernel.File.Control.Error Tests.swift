#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.File.Control.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.File.Control.Error

        @Test
        func `each case says what went wrong`() {
            let cause = Error::Error(code: .posix(EIO))
            #expect(Failure.handle(.invalid).description == "handle: invalid descriptor")
            #expect(Failure.platform(cause).description == "\(cause)")
        }
    }
#endif
