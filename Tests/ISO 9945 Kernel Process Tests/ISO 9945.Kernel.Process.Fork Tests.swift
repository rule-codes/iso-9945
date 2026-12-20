#if os(macOS)

    import Testing
    import Tagged

    import Path
    import Error
    import ISO_9945_Kernel_Test_Support

    extension ISO.`9945`.Kernel.Process.Fork {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension ISO.`9945`.Kernel.Process.Fork.Test.Unit {
        @Test
        func `Result.child is distinct from Result.parent`() {
            let child = ISO.`9945`.Kernel.Process.Fork.Result.child
            let parent = ISO.`9945`.Kernel.Process.Fork.Result.parent(
                child: ISO.`9945`.Kernel.Process.ID(123)
            )

            #expect(child != parent)
        }

        @Test
        func `Result is Sendable`() {
            let result: any Sendable = ISO.`9945`.Kernel.Process.Fork.Result.child
            #expect(result is ISO.`9945`.Kernel.Process.Fork.Result)
        }

        @Test
        func `Result is Equatable`() {
            let pid = ISO.`9945`.Kernel.Process.ID(42)
            #expect(
                ISO.`9945`.Kernel.Process.Fork.Result.child
                    == ISO.`9945`.Kernel.Process.Fork.Result.child
            )
            #expect(
                ISO.`9945`.Kernel.Process.Fork.Result.parent(child: pid)
                    == ISO.`9945`.Kernel.Process.Fork.Result.parent(child: pid)
            )
            #expect(
                ISO.`9945`.Kernel.Process.Fork.Result.parent(child: pid)
                    != ISO.`9945`.Kernel.Process.Fork.Result.parent(
                        child: ISO.`9945`.Kernel.Process.ID(99)
                    )
            )
        }
    }

    extension ISO.`9945`.Kernel.Process.Fork.Test.Integration {
        @Test(.timeLimit(.minutes(1)))
        func `spawned child process can exit with code`() throws {

            let child = try POSIXTestHelper.spawn("exit", "42")

            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            #expect(result != nil)
            #expect(result?.pid == child)
            #expect(result?.status.exited == true)
            #expect(result?.status.exit.code == 42)
        }

        @Test(.timeLimit(.minutes(1)))
        func `spawned child PID is positive`() throws {

            let child = try POSIXTestHelper.spawn("exit", "0")

            #expect(child.rawValue > 0)

            do {
                _ = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            } catch {
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `child PID matches wait result PID`() throws {

            let child = try POSIXTestHelper.spawn("exit", "0")

            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            #expect(result?.pid == child)
        }
    }

#endif
