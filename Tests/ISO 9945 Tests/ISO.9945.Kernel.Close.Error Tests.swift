#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Close.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.Close.Error

        @Test
        func `a bad descriptor and another error keep their number and text`() {
            let cause = Error::Error(code: .posix(EIO))
            #expect(Failure.handle(.invalid).code == .posix(EBADF))
            #expect(Failure.handle(.invalid).description == "handle: invalid descriptor")
            #expect(Failure.platform(cause).code == .posix(EIO))
            #expect(Failure.platform(cause).description == "\(cause)")
        }
    }
#endif
