#if os(macOS) || os(Linux)

    import Testing
    import Tagged
    import Error
    import Path
    import String
    import ISO_9945_C_Library

    import ISO_9945_Kernel_Process

    private enum Shell {
        static func start(
            _ path: Swift::String,
            _ script: Swift::String,
            identity: ISO.`9945`.Kernel.Process.Spawn.Identity
        ) throws -> ISO.`9945`.Kernel.Process.ID {
            let actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
            return try unsafe Path.scope.array([path, "-c", script] as [Swift::String], [] as [Swift::String]) {
                (
                    argv: UnsafePointer<UnsafePointer<Path.Char>?>,
                    _: UnsafePointer<UnsafePointer<Path.Char>?>
                ) throws(ISO.`9945`.Kernel.Process.Spawn.Failure) -> ISO.`9945`.Kernel.Process.ID in
                guard let executable = unsafe argv[0] else { preconditionFailure("the vector holds the path") }
                return try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                    path: executable,
                    argv: argv,
                    envp: nil,
                    actions: actions,
                    identity: identity
                )
            }
        }

        static func code(_ id: ISO.`9945`.Kernel.Process.ID) throws -> Int32? {
            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(id))
            guard case .exited(let code) = result?.status.classification else { return nil }
            return code
        }
    }

    @Suite
    struct `ISO.9945.Kernel.Process.Spawn.Identity Tests` {

        @Test(.enabled(if: geteuid() == 0))
        func `a privileged caller's child has the stated user and groups`() throws {
            let child = try Shell.start(
                "/bin/sh",
                "test \"$(id -u) $(id -g) $(id -G)\" = \"4242 4343 4343 4444\"",
                identity: .init(user: .init(_unchecked: 4242), group: .init(_unchecked: 4343), supplementary: [.init(_unchecked: 4444)])
            )
            #expect(try Shell.code(child) == 0)
        }

        @Test(.enabled(if: geteuid() != 0))
        func `another user is refused without privilege`() {
            do {
                _ = try Shell.start("/bin/sh", "true", identity: .init(user: .root))
                Issue.record("expected a refusal")
            } catch let failure as Path.String.Error<ISO.`9945`.Kernel.Process.Spawn.Failure> {
                guard case .body(let refused) = failure else {
                    Issue.record("\(failure)")
                    return
                }
                #expect(refused.step == .user)
                #expect(refused.code == .posix(EPERM))
            } catch {
                Issue.record("\(error)")
            }
        }

        @Test
        func `a program that cannot run is the execute step and leaves no child`() {
            do {
                _ = try Shell.start("/no/such/program", "true", identity: .init(user: .init(_unchecked: geteuid())))
                Issue.record("expected a failure")
            } catch let failure as Path.String.Error<ISO.`9945`.Kernel.Process.Spawn.Failure> {
                guard case .body(let refused) = failure else {
                    Issue.record("\(failure)")
                    return
                }
                #expect(refused.step == .execute)
                #expect(refused.code == .posix(ENOENT))
            } catch {
                Issue.record("\(error)")
            }
        }
    }

#endif
