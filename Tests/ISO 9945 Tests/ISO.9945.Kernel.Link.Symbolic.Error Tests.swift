#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Link.Symbolic.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.Link.Symbolic.Error

        private static let cases: [(Failure, Int32, Swift.String)] = [
            (.notFound, ENOENT, "path not found"),
            (.permission, EACCES, "permission denied"),
            (.notPermitted, EPERM, "operation not permitted"),
            (.exists, EEXIST, "path already exists"),
            (.notDirectory, ENOTDIR, "path component is not a directory"),
            (.readOnly, EROFS, "read-only filesystem"),
            (.noSpace, ENOSPC, "no space left on device"),
            (.loop, ELOOP, "too many symbolic links"),
            (.nameTooLong, ENAMETOOLONG, "path name too long"),
            (.notSymbolicLink, EINVAL, "not a symbolic link"),
            (.bufferTooSmall, ERANGE, "buffer too small"),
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
