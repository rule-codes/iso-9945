#if os(macOS) || os(Linux)
    import Error
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    @testable import ISO_9945_Kernel_Process

    private typealias Process = ISO.`9945`.Kernel.Process

    enum Way: CaseIterable {
        case plain
        case identified

        func start(
            _ arguments: [Swift::String],
            isolation: ISO.`9945`.Kernel.Process.Spawn.Isolation = .inherited,
            group: ISO.`9945`.Kernel.Process.Group.Target? = nil,
            session: ISO.`9945`.Kernel.Process.Spawn.Session = .inherited,
            quality: UInt32? = nil
        ) throws -> ISO.`9945`.Kernel.Process.ID {
            let identity = self == .plain ? Process.Spawn.Identity() : .init(user: .init(_unchecked: geteuid()))
            let actions = try Process.Spawn.Actions()
            return try unsafe Path.scope.array(arguments, [] as [Swift::String]) {
                (
                    argv: UnsafePointer<UnsafePointer<Path.Char>?>,
                    envp: UnsafePointer<UnsafePointer<Path.Char>?>
                ) throws(ISO.`9945`.Kernel.Process.Spawn.Failure) -> ISO.`9945`.Kernel.Process.ID in
                try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                    path: argv[0]!,
                    argv: argv,
                    envp: envp,
                    actions: actions,
                    isolation: isolation,
                    group: group,
                    session: session,
                    quality: quality,
                    identity: identity
                )
            }
        }

        func failure(_ arguments: [Swift::String], quality: UInt32? = nil) -> ISO.`9945`.Kernel.Process.Spawn.Failure? {
            do {
                _ = try start(arguments, quality: quality)
                return nil
            } catch let error as Path.String.Error<ISO.`9945`.Kernel.Process.Spawn.Failure> {
                guard case .body(let failure) = error else { return nil }
                return failure
            } catch {
                return nil
            }
        }
    }

    @Suite
    struct `ISO 9945.Kernel.Process.Spawn.Placement Tests` {

        private func end(_ child: ISO.`9945`.Kernel.Process.ID) throws {
            try Process.Kill.kill(child, .kill)
            _ = try Process.Wait.wait(.process(child))
        }

        @Test(.timeLimit(.minutes(1)), arguments: Way.allCases)
        func `a child stays in its caller's session and group unless asked`(way: Way) throws {
            let child = try way.start(["/bin/sleep", "30"])
            let session = try Process.Session.id(of: child)
            let group = try Process.Group.id(of: child)
            try end(child)

            #expect(try session == Process.Session.id(of: .current))
            #expect(try group == Process.Group.id(of: .current))
        }

        @Test(.timeLimit(.minutes(1)), arguments: Way.allCases)
        func `a child leads a session of its own when asked`(way: Way) throws {
            let child = try way.start(["/bin/sleep", "30"], session: .new)
            let session = try Process.Session.id(of: child)
            try end(child)

            #expect(session.underlying == Int32(child))
        }

        @Test(.timeLimit(.minutes(1)), arguments: Way.allCases)
        func `a child joins the group of another when asked`(way: Way) throws {
            let leader = try way.start(["/bin/sleep", "30"], group: .same)
            let member = try way.start(["/bin/sleep", "30"], group: .id(.init(_unchecked: Int32(leader))))
            let groups = try [Process.Group.id(of: leader), Process.Group.id(of: member)]
            try end(member)
            try end(leader)

            #expect(groups.map(\.underlying) == [Int32(leader), Int32(leader)])
        }

        @Test(.timeLimit(.minutes(1)), arguments: Way.allCases)
        func `only an isolated child starts without the signals its caller ignores`(way: Way) throws {
            let previous = signal(SIGUSR2, SIG_IGN)
            defer { signal(SIGUSR2, previous) }
            let script = ["/bin/sh", "-c", "kill -USR2 $$; exit 0"]

            let inherited = try Process.Wait.wait(.process(way.start(script)))
            let isolated = try Process.Wait.wait(.process(way.start(script, isolation: .isolated)))

            #expect(inherited?.status.exit.code == 0)
            #expect(isolated?.status.terminating.signal?.rawValue == SIGUSR2)
        }

        @Test(arguments: Way.allCases)
        func `a missing program is the execute step`(way: Way) {
            #expect(way.failure(["/no/such/program"]) == .init(step: .execute, code: .posix(ENOENT)))
        }

        @Test
        func `a child with an identity takes no quality`() {
            #expect(Way.identified.failure(["/bin/sh"], quality: 1) == .init(step: .quality, code: .posix(ENOTSUP)))
        }

        #if os(Linux)
            @Test
            func `a system without qualities of service refuses one`() {
                #expect(Way.plain.failure(["/bin/sh"], quality: 1)?.code == .posix(ENOTSUP))
            }
        #endif

        @Test(.timeLimit(.minutes(1)))
        func `a child that still runs is not waited for without a hang`() throws {
            let child = try Way.plain.start(["/bin/sleep", "30"])
            let result = try Process.Wait.wait(.process(child), options: .no.hang)
            try end(child)

            #expect(result == nil)
        }

        @Test
        func `a missing program is refused without actions`() {
            #expect(throws: Path.String.Error<ISO.`9945`.Kernel.Process.Error>.body(.spawn(.posix(ENOENT)))) {
                try unsafe Path.scope.array(["/no/such/program"] as [Swift::String], [] as [Swift::String]) {
                    (
                        argv: UnsafePointer<UnsafePointer<Path.Char>?>,
                        envp: UnsafePointer<UnsafePointer<Path.Char>?>
                    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                    try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(path: argv[0]!, argv: argv, envp: envp)
                }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a child started without actions gets its arguments and environment`() throws {
            let child = try unsafe Path.scope.array(
                ["/bin/sh", "-c", "exit $CODE"] as [Swift::String],
                ["CODE=77"] as [Swift::String]
            ) {
                (
                    argv: UnsafePointer<UnsafePointer<Path.Char>?>,
                    envp: UnsafePointer<UnsafePointer<Path.Char>?>
                ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(path: argv[0]!, argv: argv, envp: envp)
            }

            #expect(try Process.Wait.wait(.process(child))?.status.classification == .exited(code: 77))
        }
    }
#endif
