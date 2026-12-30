#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.Directory.Error

        @Test
        func `each case says what went wrong`() {
            let cause = Error::Error(code: .posix(EMFILE))
            let errors: [Failure] = [
                .notFound, .permission, .notDirectory, .tooManyOpenFiles, .io, .closed, .platform(cause),
            ]
            #expect(
                errors.map(\.description) == [
                    "directory not found", "permission denied", "not a directory", "too many open files", "I/O error",
                    "directory stream used after close", "\(cause)",
                ]
            )
        }
    }
#endif
