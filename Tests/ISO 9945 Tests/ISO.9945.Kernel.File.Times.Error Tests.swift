#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.File.Times.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.File.Times.Error

        private static let cases: [(Failure, Int32, Swift.String)] = [
            (.path(.notFound), ENOENT, "file times path error: notFound"),
            (.path(.tooLong), ENAMETOOLONG, "file times path error: tooLong"),
            (.path(.loop), ELOOP, "file times path error: loop"),
            (.permission(.forbidden), EACCES, "file times permission error: forbidden"),
            (.permission(.notPermitted), EPERM, "file times permission error: notPermitted"),
            (.permission(.readOnlyFilesystem), EROFS, "file times permission error: readOnlyFilesystem"),
            (.io(.hardware), EIO, "file times I/O error: hardware"),
            (.unrepresentable, EOVERFLOW, "file times error: requested time is not representable as this platform's time_t"),
        ]

        @Test
        func `each case has its error number and says what went wrong`() {
            for (error, number, text) in Self.cases {
                #expect(error.code == .posix(number))
                #expect(error.description == text)
            }
        }

        @Test
        func `another error of the platform is kept`() {
            let cause = Error::Error(code: .posix(EMFILE))
            #expect(Failure.platform(cause).code == .posix(EMFILE))
            #expect(Failure.platform(cause).description == "file times error: \(cause)")
        }
    }
#endif
