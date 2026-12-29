#if os(macOS) || os(Linux)
    import Error
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    @testable import ISO_9945_Kernel_Process

    private typealias Process = ISO.`9945`.Kernel.Process

    @Suite
    struct `ISO 9945.Kernel.Process.Refusal Tests` {

        private let missing = ISO.`9945`.Kernel.Process.ID(Int32.max)

        @Test(.timeLimit(.minutes(1)))
        func `every call that names a missing process says so`() {
            #expect(throws: Process.Error.kill(.posix(ESRCH))) { try Process.Kill.kill(missing, .kill) }
            #expect(throws: Process.Error.group(.posix(ESRCH))) { try Process.Group.id(of: missing) }
            #expect(throws: Process.Error.group(.posix(ESRCH))) { try Process.Group.set(.id(missing), to: .same) }
            #expect(throws: Process.Error.session(.posix(ESRCH))) { try Process.Session.id(of: missing) }
            #expect(throws: Process.Error.wait(.posix(ECHILD))) { try Process.Wait.wait(.process(missing)) }
            #expect(throws: Process.Error.wait(.posix(ECHILD))) { try Process.Wait.exit(of: missing) }
        }

        @Test(.timeLimit(.minutes(1)))
        func `the group no number can negate is refused`() {
            #expect(throws: Process.Error.wait(.posix(EINVAL))) {
                try Process.Wait.wait(.group(.init(_unchecked: .min)))
            }
        }

        @Test
        func `a fork reads as the child, the parent or its error`() throws {
            #expect(try Process.Fork.Result(0) == .child)
            #expect(try Process.Fork.Result(12) == .parent(child: Process.ID(12)))
            #expect(throws: Process.Error.fork(.posix(EAGAIN))) {
                errno = EAGAIN
                _ = try Process.Fork.Result(-1)
            }
        }

        @Test
        func `a descriptor no process can have is refused by the actions`() throws {
            var actions = try Process.Spawn.Actions()

            #expect(throws: Process.Error.spawn(.posix(EBADF))) { try actions.add(close: .init(_raw: -1)) }
            #expect(throws: Process.Error.spawn(.posix(EBADF))) { try actions.add(dup2: .invalid, to: .init(_raw: -1)) }
            #expect(throws: Process.Error.spawn(.posix(EBADF))) {
                try "/dev/null".utf8CString.withUnsafeBytes { path in
                    try unsafe actions.add(
                        open: .init(_raw: -1),
                        path: path.baseAddress!.assumingMemoryBound(to: Path.Char.self),
                        flags: O_RDONLY,
                        mode: 0
                    )
                }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `isolation is done, missing or refused`() throws {
            #if canImport(Darwin) || canImport(Glibc)
                var actions = try Process.Spawn.Actions()
                #expect(try actions.isolate())
            #endif
            #expect(try Process.Spawn.Actions.isolated(0))
            #expect(try !Process.Spawn.Actions.isolated(ENOTSUP))
            #expect(throws: Process.Error.spawn(.posix(ENOMEM))) { try Process.Spawn.Actions.isolated(ENOMEM) }
        }

        @Test
        func `a mode is read by its permission bits`() throws {
            var actions = try Process.Spawn.Actions()
            let path: [UInt8] = Array("/dev/null".utf8) + [0]

            #expect(throws: Never.self) {
                try path.withUnsafeBufferPointer { buffer in
                    try unsafe actions.add(open: .stdin, path: buffer.baseAddress!, flags: O_RDONLY, mode: .max)
                }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `each number of a step names it, and any other names the fork`() {
            for (index, step) in Process.Spawn.Step.allCases.enumerated() {
                #expect(Process.Spawn.Step(Int32(index)) == step)
            }
            for number in [Int32.min, -1, Int32(Process.Spawn.Step.allCases.count), .max] {
                #expect(Process.Spawn.Step(number) == .fork)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `an error says which call failed`() {
            let code = Error::Error.Code.posix(EPERM)
            let texts: [(ISO.`9945`.Kernel.Process.Error, Swift::String)] = [
                (.fork(code), "fork failed"),
                (.execute(code), "execute failed"),
                (.wait(code), "wait failed"),
                (.kill(code), "kill failed"),
                (.session(code), "session operation failed"),
                (.group(code), "process group operation failed"),
                (.spawn(code), "spawn failed"),
            ]

            for (error, text) in texts {
                #expect(error.description == "\(text): \(code)")
                #expect(error.code == code)
            }
        }

        @Test
        func `only a POSIX code of a known kind has a meaning`() {
            #expect(Process.Error.fork(.posix(ENOMEM)).semantic == .resourceLimit)
            #expect(Process.Error.fork(.posix(EIO)).semantic == nil)
            #expect(Process.Error.fork(.win32(5)).semantic == nil)
        }
    }
#endif
