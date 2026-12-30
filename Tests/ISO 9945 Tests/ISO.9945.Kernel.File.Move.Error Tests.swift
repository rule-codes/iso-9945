#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.File.Move.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.File.Move.Error

        private static let cases: [(Failure, Int32, Swift.String)] = [
            (.notFound, ENOENT, "source path not found"),
            (.permission, EACCES, "permission denied"),
            (.notPermitted, EPERM, "operation not permitted"),
            (.crossDevice, EXDEV, "cross-device move not supported"),
            (.exists, EEXIST, "destination exists"),
            (.notSupported, ENOTSUP, "operation not supported by this file system"),
            (.notEmpty, ENOTEMPTY, "destination directory not empty"),
            (.notDirectory, ENOTDIR, "path component is not a directory"),
            (.invalidArgument, EINVAL, "invalid argument"),
            (.isDirectory, EISDIR, "cannot overwrite directory with file"),
            (.readOnly, EROFS, "read-only filesystem"),
            (.loop, ELOOP, "too many symbolic links"),
            (.nameTooLong, ENAMETOOLONG, "path name too long"),
            (.noSpace, ENOSPC, "no space left on device"),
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
