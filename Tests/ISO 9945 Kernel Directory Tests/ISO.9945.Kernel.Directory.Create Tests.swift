#if Directory && Environment
    @_spi(Syscall) import ISO_9945
    @testable import ISO_9945_Kernel_Directory
    import ISO_9945_C_Library
    import Error
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Create Tests` {

        @Test(
            arguments: [
                (ENOENT, .notFound),
                (EACCES, .permission),
                (EPERM, .notPermitted),
                (EEXIST, .exists),
                (ENOTDIR, .notDirectory),
                (EROFS, .readOnly),
                (ENOSPC, .noSpace),
                (ELOOP, .loop),
                (ENAMETOOLONG, .nameTooLong),
                (EIO, .platform(Error::Error(code: .posix(EIO)))),
            ] as [(Int32, ISO.`9945`.Kernel.Directory.Create.Error)]
        )
        func `each error number the system gives has its meaning`(
            number: Int32,
            meaning: ISO.`9945`.Kernel.Directory.Create.Error
        ) {
            errno = number

            #expect(ISO.`9945`.Kernel.Directory.Create.Error.current() == meaning)
            #expect(meaning.code == .posix(number))
        }

        @Test
        func `a created directory is listed in its parent and cannot be created again`() throws {
            try Scenario.scratch { root in
                let child = root + "/child"
                let created = try Scenario.create(child)
                let again = try Scenario.create(child)
                #expect(created == nil)
                #expect(again == .exists)
                #expect(try Scenario.names(of: root)[Scenario.name("child")] == .some(.directory))
                _ = try Scenario.remove(child)
            }
        }

        @Test
        func `a directory cannot be created below a missing one`() throws {
            try Scenario.scratch { root in
                let failure = try Scenario.create(root + "/missing/child")
                #expect(failure == .notFound)
            }
        }

        @Test
        func `an absolute path ignores the descriptor it is relative to`() throws {
            try Scenario.scratch { root in
                let child = root + "/child"
                let failure = try Scenario.failure(child) { path throws(Scenario.Directory.Create.Error) in
                    try Scenario.Directory.Create.create(path, relativeTo: .invalid)
                }
                #expect(failure == nil)
                #expect(try Scenario.names(of: root)[Scenario.name("child")] == .some(.directory))
                _ = try Scenario.remove(child)
            }
        }

        @Test
        func `a relative path needs an open descriptor`() throws {
            let failure = try Scenario.failure("child") { path throws(Scenario.Directory.Create.Error) in
                try Scenario.Directory.Create.create(path, relativeTo: .invalid)
            }
            guard case .platform = failure else {
                Issue.record("Expected a platform error, got \(Swift::String(describing: failure))")
                return
            }
        }
    }
#endif
