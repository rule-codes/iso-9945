#if os(Linux)
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    import Tagged
    import Testing

    @Suite
    struct `ISO 9945.Kernel.Process.Own Tests` {

        @Test(.timeLimit(.minutes(1)))
        func `a process leads a group of its own`() async {
            await #expect(processExitsWith: .success) {
                try ISO.`9945`.Kernel.Process.Group.set(.current, to: .same)
                #expect(getpgid(0) == getpid())
                try ISO.`9945`.Kernel.Process.Group.set(.id(.current), to: .id(.init(_unchecked: getpid())))
                #expect(try ISO.`9945`.Kernel.Process.Group.id(of: .current).underlying == getpid())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a session is created once, and refused to the leader of a group`() async {
            await #expect(processExitsWith: .success) {
                switch try ISO.`9945`.Kernel.Process.Fork.fork() {
                case .child:
                    let session = try ISO.`9945`.Kernel.Process.Session.create()
                    let isOwn = session.underlying == getpid()
                    let isRefused: Bool
                    do throws(ISO.`9945`.Kernel.Process.Error) {
                        _ = try ISO.`9945`.Kernel.Process.Session.create()
                        isRefused = false
                    } catch {
                        isRefused = error == .session(.posix(EPERM))
                    }
                    ISO.`9945`.Kernel.Process.Exit.now(isOwn && isRefused ? 0 : 1)

                case .parent(let child):
                    let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
                    #expect(result?.status.exit.code == 0)
                }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a normal exit runs the handlers, and an immediate one does not`() async {
            await #expect(processExitsWith: .exitCode(3)) {
                atexit { _exit(3) }
                ISO.`9945`.Kernel.Process.Exit.normal(5)
            }
            await #expect(processExitsWith: .exitCode(5)) {
                atexit { _exit(3) }
                ISO.`9945`.Kernel.Process.Exit.now(5)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `waiting for any child or any child of the group collects it`() async {
            await #expect(processExitsWith: .success) {
                for selector in [ISO.`9945`.Kernel.Process.Wait.Selector.any, .current, .group(.init(_unchecked: getpgid(0)))] {
                    switch try ISO.`9945`.Kernel.Process.Fork.fork() {
                    case .child:
                        ISO.`9945`.Kernel.Process.Exit.now(7)

                    case .parent(let child):
                        let result = try ISO.`9945`.Kernel.Process.Wait.wait(selector)
                        #expect(result?.pid == child)
                        #expect(result?.status.exit.code == 7)
                    }
                }
            }
        }
    }
#endif
