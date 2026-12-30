#if Directory && Environment
    import ISO_9945
    @testable import ISO_9945_Kernel_Directory
    import ISO_9945_C_Library
    import Error
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Remove Tests` {

        @Test(
            arguments: [
                (ENOENT, .notFound),
                (EACCES, .permission),
                (EPERM, .notPermitted),
                (ENOTEMPTY, .notEmpty),
                (ENOTDIR, .notDirectory),
                (EBUSY, .busy),
                (EROFS, .readOnly),
                (ELOOP, .loop),
                (ENAMETOOLONG, .nameTooLong),
                (EIO, .platform(Error::Error(code: .posix(EIO)))),
            ] as [(Int32, ISO.`9945`.Kernel.Directory.Remove.Error)]
        )
        func `each error number the system gives has its meaning`(
            number: Int32,
            meaning: ISO.`9945`.Kernel.Directory.Remove.Error
        ) {
            errno = number

            #expect(ISO.`9945`.Kernel.Directory.Remove.Error.current() == meaning)
            #expect(meaning.code == .posix(number))
        }

        @Test
        func `only an empty directory is removed, and only once`() throws {
            try Scenario.scratch { root in
                let outer = root + "/outer"
                let inner = outer + "/inner"
                _ = try Scenario.create(outer)
                _ = try Scenario.create(inner)

                #expect(try Scenario.remove(outer) == .notEmpty)
                #expect(try Scenario.remove(inner) == nil)
                #expect(try Scenario.remove(outer) == nil)
                #expect(try Scenario.remove(outer) == .notFound)
            }
        }
    }
#endif
