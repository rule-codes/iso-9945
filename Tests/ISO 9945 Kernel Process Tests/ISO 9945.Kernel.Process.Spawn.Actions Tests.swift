#if File
    #if os(macOS) || os(Linux)

        import Testing
        import Path
        import String

        import ISO_9945_C_Library
        import ISO_9945_Kernel_Test_Support

        @Suite
        struct `ISO.9945.Kernel.Process.Spawn.Actions Tests` {

            @Test
            func `Actions() succeeds and deinit cleans up`() throws {

                _ = try ISO.`9945`.Kernel.Process.Spawn.Actions()

                _ = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                _ = try ISO.`9945`.Kernel.Process.Spawn.Actions()
            }

            @Test
            func `Target constants are distinct and Equatable`() {
                let stdin = ISO.`9945`.Kernel.Process.Spawn.Actions.Target.stdin
                let stdout = ISO.`9945`.Kernel.Process.Spawn.Actions.Target.stdout
                let stderr = ISO.`9945`.Kernel.Process.Spawn.Actions.Target.stderr
                #expect(stdin != stdout)
                #expect(stdout != stderr)
                #expect(stdin != stderr)

                #expect(stdin == ISO.`9945`.Kernel.Process.Spawn.Actions.Target.stdin)
            }

            @Test
            func `add(close: .stdin) succeeds`() throws {
                var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                try actions.add(close: .stdin)
            }

            @Test
            func `add(dup2: …, to: .stdout) succeeds`() throws {
                var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
                try actions.add(dup2: pipe.write, to: .stdout)
                try actions.add(close: .init(pipe.read))
            }

            @Test
            func `add(chdir: …) accepts a NUL-terminated path`() throws {
                var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                try Path.scope("/tmp") {
                    (borrowed: borrowing Path.Borrowed) throws(ISO.`9945`.Kernel.Process.Error) in
                    try unsafe actions.add(chdir: borrowed.pointer)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `Spawn with no envp gives the child the caller's environment`() throws {
                let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
                var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                try actions.add(dup2: pipe.write, to: .stdout)
                try actions.add(close: .init(pipe.read))

                let argv: [Swift::String] = ["/usr/bin/env"]
                let pid: ISO.`9945`.Kernel.Process.ID = try unsafe Path.scope.array(argv, [Swift::String]()) {
                    (
                        argvPtr: UnsafePointer<UnsafePointer<Path.Char>?>,
                        _: UnsafePointer<UnsafePointer<Path.Char>?>
                    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                    try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                        path: argvPtr[0]!,
                        argv: argvPtr,
                        envp: nil,
                        actions: actions
                    )
                }

                let readEnd = try ISO.`9945`.Kernel.Pipe.Close.write(pipe)

                var bytes: [UInt8] = []
                var chunk = [UInt8](repeating: 0, count: 256)
                while true {
                    let n = try chunk.withUnsafeMutableBufferPointer {
                        (
                            raw: inout UnsafeMutableBufferPointer<UInt8>
                        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal in
                        let buf = UnsafeMutableRawBufferPointer(raw)
                        return try unsafe ISO.`9945`.Kernel.IO.Read.read(readEnd, into: buf)
                    }
                    if n == 0 { break }
                    bytes.append(contentsOf: chunk.prefix(n))
                }
                let captured = Swift::String(decoding: bytes, as: UTF8.self)
                #expect(captured.split(separator: "\n").contains { $0.hasPrefix("PATH=") })

                let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(pid))
                #expect(result?.status.exit.code == 0)
            }

            @Test(.timeLimit(.minutes(1)))
            func `Spawn /bin/echo with stdout redirected to a pipe captures the output`() throws {
                let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
                var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                try actions.add(dup2: pipe.write, to: .stdout)
                try actions.add(close: .init(pipe.read))

                let argv: [Swift::String] = ["/bin/echo", "hello-from-spawn"]
                let envp: [Swift::String] = []
                let pid: ISO.`9945`.Kernel.Process.ID = try unsafe Path.scope.array(argv, envp) {
                    (
                        argvPtr: UnsafePointer<UnsafePointer<Path.Char>?>,
                        envpPtr: UnsafePointer<UnsafePointer<Path.Char>?>
                    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                    try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                        path: argvPtr[0]!,
                        argv: argvPtr,
                        envp: envpPtr,
                        actions: actions
                    )
                }

                let readEnd = try ISO.`9945`.Kernel.Pipe.Close.write(pipe)

                var bytes: [UInt8] = []
                var chunk = [UInt8](repeating: 0, count: 256)
                while true {
                    let n = try chunk.withUnsafeMutableBufferPointer {
                        (
                            raw: inout UnsafeMutableBufferPointer<UInt8>
                        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal in
                        let buf = UnsafeMutableRawBufferPointer(raw)
                        return try unsafe ISO.`9945`.Kernel.IO.Read.read(readEnd, into: buf)
                    }
                    if n == 0 { break }
                    bytes.append(contentsOf: chunk.prefix(n))
                }
                let captured = Swift::String(decoding: bytes, as: UTF8.self)
                #expect(captured == "hello-from-spawn\n")

                let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(pid))
                #expect(result?.status.exit.code == 0)
            }

            @Test(.timeLimit(.minutes(1)))
            func `Spawn /bin/pwd with addchdir → child's cwd is the supplied path`() throws {
                let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
                var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                try actions.add(dup2: pipe.write, to: .stdout)
                try actions.add(close: .init(pipe.read))
                try Path.scope("/tmp") {
                    (borrowed: borrowing Path.Borrowed) throws(ISO.`9945`.Kernel.Process.Error) in
                    try unsafe actions.add(chdir: borrowed.pointer)
                }

                let argv: [Swift::String] = ["/bin/pwd"]
                let envp: [Swift::String] = []
                let pid: ISO.`9945`.Kernel.Process.ID = try unsafe Path.scope.array(argv, envp) {
                    (
                        argvPtr: UnsafePointer<UnsafePointer<Path.Char>?>,
                        envpPtr: UnsafePointer<UnsafePointer<Path.Char>?>
                    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                    try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                        path: argvPtr[0]!,
                        argv: argvPtr,
                        envp: envpPtr,
                        actions: actions
                    )
                }

                let readEnd = try ISO.`9945`.Kernel.Pipe.Close.write(pipe)

                var bytes: [UInt8] = []
                var chunk = [UInt8](repeating: 0, count: 256)
                while true {
                    let n = try chunk.withUnsafeMutableBufferPointer {
                        (
                            raw: inout UnsafeMutableBufferPointer<UInt8>
                        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal in
                        let buf = UnsafeMutableRawBufferPointer(raw)
                        return try unsafe ISO.`9945`.Kernel.IO.Read.read(readEnd, into: buf)
                    }
                    if n == 0 { break }
                    bytes.append(contentsOf: chunk.prefix(n))
                }
                var text = Swift::String(decoding: bytes, as: UTF8.self)
                while text.last == "\n" || text.last == "\r" { text.removeLast() }

                #expect(text == "/tmp" || text == "/private/tmp", "got: \(text)")

                let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(pid))
                #expect(result?.status.exit.code == 0)
            }

            @Test(.timeLimit(.minutes(1)), arguments: [ISO.`9945`.Kernel.Process.Spawn.Isolation.inherited, .isolated])
            func `a spawned child leads a group of its own when asked`(isolation: ISO.`9945`.Kernel.Process.Spawn.Isolation) throws {
                for own in [false, true] {
                    var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                    if isolation == .isolated {
                        guard try actions.isolate() else { return }
                    }
                    let argv: [Swift::String] = ["/bin/sleep", "30"]
                    let envp: [Swift::String] = []
                    let pid: ISO.`9945`.Kernel.Process.ID = try unsafe Path.scope.array(argv, envp) {
                        (
                            argvPtr: UnsafePointer<UnsafePointer<Path.Char>?>,
                            envpPtr: UnsafePointer<UnsafePointer<Path.Char>?>
                        ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                        try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                            path: argvPtr[0]!,
                            argv: argvPtr,
                            envp: envpPtr,
                            actions: actions,
                            isolation: isolation,
                            group: own ? .same : nil
                        )
                    }
                    #expect(try !ISO.`9945`.Kernel.Process.Wait.exit(of: pid, options: .no.hang))
                    let group = try ISO.`9945`.Kernel.Process.Group.id(of: pid)
                    #expect((group.underlying == Int32(pid)) == own)
                    try ISO.`9945`.Kernel.Process.Kill.kill(pid, .kill)
                    _ = try ISO.`9945`.Kernel.Process.Wait.wait(.process(pid))
                }
            }

            private func shellExitCode(
                _ script: Swift::String,
                actions: borrowing ISO.`9945`.Kernel.Process.Spawn.Actions,
                isolation: ISO.`9945`.Kernel.Process.Spawn.Isolation
            ) throws -> Int32? {
                let argv: [Swift::String] = ["/bin/sh", "-c", script]
                let envp: [Swift::String] = []
                let pid: ISO.`9945`.Kernel.Process.ID = try unsafe Path.scope.array(argv, envp) {
                    (
                        argvPtr: UnsafePointer<UnsafePointer<Path.Char>?>,
                        envpPtr: UnsafePointer<UnsafePointer<Path.Char>?>
                    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                    try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                        path: argvPtr[0]!,
                        argv: argvPtr,
                        envp: envpPtr,
                        actions: actions,
                        isolation: isolation
                    )
                }
                let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(pid))
                return result?.status.exit.code
            }

            @Test(.timeLimit(.minutes(1)))
            func `an isolated spawn keeps a stray descriptor from the child`() throws {
                let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
                #expect(fcntl(pipe.read._raw, F_SETFD, 0) == 0)
                let script = "[ -e /dev/fd/\(pipe.read._raw) ]"

                let plain = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                #expect(try shellExitCode(script, actions: plain, isolation: .inherited) == 0)

                var actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                guard try actions.isolate() else { return }
                #expect(try shellExitCode(script, actions: actions, isolation: .isolated) == 1)
            }

            @Test(.timeLimit(.minutes(1)))
            func `an isolated spawn clears the signal mask`() throws {
                var blocked = sigset_t()
                var previous = sigset_t()
                unsafe sigemptyset(&blocked)
                unsafe sigaddset(&blocked, SIGUSR1)
                unsafe pthread_sigmask(SIG_BLOCK, &blocked, &previous)
                defer { unsafe pthread_sigmask(SIG_SETMASK, &previous, nil) }

                let script = "kill -USR1 $$; exit 0"
                let actions = try ISO.`9945`.Kernel.Process.Spawn.Actions()
                #expect(try shellExitCode(script, actions: actions, isolation: .inherited) == 0)
                #expect(try shellExitCode(script, actions: actions, isolation: .isolated) == nil)
            }
        }

    #endif
#endif
