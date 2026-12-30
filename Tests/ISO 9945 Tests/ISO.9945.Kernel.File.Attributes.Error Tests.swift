#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.File.Attributes.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.File.Attributes.Error

        private static let cases: [(Failure, Int32, Swift.String)] = [
            (.path(.notFound), ENOENT, "file attributes path error: notFound"),
            (.path(.tooLong), ENAMETOOLONG, "file attributes path error: tooLong"),
            (.path(.loop), ELOOP, "file attributes path error: loop"),
            (.permission(.forbidden), EACCES, "file attributes permission error: forbidden"),
            (.permission(.notPermitted), EPERM, "file attributes permission error: notPermitted"),
            (.permission(.readOnlyFilesystem), EROFS, "file attributes permission error: readOnlyFilesystem"),
            (.io(.hardware), EIO, "file attributes I/O error: hardware"),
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
            #expect(Failure.platform(cause).description == "file attributes error: \(cause)")
        }
    }
#endif
