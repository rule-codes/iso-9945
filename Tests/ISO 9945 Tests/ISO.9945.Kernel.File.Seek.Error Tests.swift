#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.File.Seek.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.File.Seek.Error

        private static let cases: [(Failure, Int32, Swift.String)] = [
            (.invalidDescriptor, EBADF, "Invalid file descriptor"),
            (.invalidSeek, EINVAL, "Invalid seek request (unrecognized whence, negative resulting offset, or offset beyond the device's maximum)"),
            (.notSeekable, ESPIPE, "File descriptor is not seekable (pipe, socket, or FIFO)"),
            (.overflow, EOVERFLOW, "Resulting offset would overflow"),
        ]

        @Test
        func `each case has its error number and says what went wrong`() {
            for (error, number, text) in Self.cases {
                #expect(error.code == .posix(number))
                #expect(error.description == text)
            }
        }

        @Test
        func `another error number is kept`() {
            let error = Failure.platform(code: .posix(EIO))
            #expect(error.code == .posix(EIO))
            #expect(error.description == "Seek failed: \(Error::Error.Code.posix(EIO))")
        }
    }
#endif
