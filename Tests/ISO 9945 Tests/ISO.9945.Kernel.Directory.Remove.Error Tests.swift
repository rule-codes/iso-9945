#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Remove.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.Directory.Remove.Error

        private static let cases: [(Failure, Int32, Swift.String)] = [
            (.notFound, ENOENT, "directory not found"),
            (.permission, EACCES, "permission denied"),
            (.notPermitted, EPERM, "operation not permitted"),
            (.notEmpty, ENOTEMPTY, "directory not empty"),
            (.notDirectory, ENOTDIR, "not a directory"),
            (.busy, EBUSY, "directory busy"),
            (.readOnly, EROFS, "read-only filesystem"),
            (.loop, ELOOP, "too many symbolic links"),
            (.nameTooLong, ENAMETOOLONG, "path name too long"),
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
            #expect(Failure.platform(cause).description == "\(cause)")
        }
    }
#endif
