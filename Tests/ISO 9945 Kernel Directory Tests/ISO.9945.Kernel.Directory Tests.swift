#if Directory && Environment
    import ISO_9945
    @testable import ISO_9945_Kernel_Directory
    import ISO_9945_C_Library
    import Error
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory Tests` {

        @Test(
            arguments: [
                (ENOENT, .notFound),
                (EACCES, .permission),
                (ENOTDIR, .notDirectory),
                (EMFILE, .tooManyOpenFiles),
                (ENFILE, .tooManyOpenFiles),
                (EIO, .platform(Error::Error(code: .posix(EIO)))),
            ] as [(Int32, ISO.`9945`.Kernel.Directory.Error)]
        )
        func `each error number the system gives has its meaning`(
            number: Int32,
            meaning: ISO.`9945`.Kernel.Directory.Error
        ) {
            errno = number

            #expect(ISO.`9945`.Kernel.Directory.Error.currentOpen() == meaning)
        }

        @Test(arguments: [
            ("/nonexistent/directory", ISO.`9945`.Kernel.Directory.Error.notFound),
            ("/dev/null", .notDirectory),
        ])
        func `only a directory that exists is opened`(text: Swift::String, expected: ISO.`9945`.Kernel.Directory.Error) throws {
            let failure = try Scenario.failure(text) { path throws(Scenario.Directory.Error) in
                _ = try Scenario.Directory.open(at: path)
            }
            #expect(failure == expected)
        }
    }
#endif
