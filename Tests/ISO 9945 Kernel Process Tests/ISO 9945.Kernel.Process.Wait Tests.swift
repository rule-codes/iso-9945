#if os(macOS)

    import Testing
    import Tagged

    import Path
    import Error
    import ISO_9945_Kernel_Test_Support
    extension ISO.`9945`.Kernel.Process.Wait {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension ISO.`9945`.Kernel.Process.Wait.Test.Unit {
        @Test
        func `Selector cases are distinct`() {
            let pid = ISO.`9945`.Kernel.Process.ID(123)
            let pgid = ISO.`9945`.Kernel.Process.Group.ID(456)

            let cases: [ISO.`9945`.Kernel.Process.Wait.Selector] = [
                .any,
                .process(pid),
                .group(pgid),
                .current,
            ]

            for (i, a) in cases.enumerated() {
                for (j, b) in cases.enumerated() {
                    if i != j {
                        #expect(a != b, "Cases at index \(i) and \(j) should be different")
                    }
                }
            }
        }

        @Test
        func `Selector is Sendable`() {
            let selector: any Sendable = ISO.`9945`.Kernel.Process.Wait.Selector.any
            #expect(selector is ISO.`9945`.Kernel.Process.Wait.Selector)
        }

        @Test
        func `Selector is Equatable`() {
            let pid = ISO.`9945`.Kernel.Process.ID(42)
            #expect(
                ISO.`9945`.Kernel.Process.Wait.Selector.any
                    == ISO.`9945`.Kernel.Process.Wait.Selector.any
            )
            #expect(
                ISO.`9945`.Kernel.Process.Wait.Selector.process(pid)
                    == ISO.`9945`.Kernel.Process.Wait.Selector.process(pid)
            )
        }
    }

    extension ISO.`9945`.Kernel.Process.Wait.Test.Unit {
        @Test
        func `Options is OptionSet`() {
            let options: ISO.`9945`.Kernel.Process.Wait.Options = [.untraced, .continued]
            #expect(options.contains(.untraced))
            #expect(options.contains(.continued))
        }

        @Test
        func `no.hang accessor works`() {
            let noHang = ISO.`9945`.Kernel.Process.Wait.Options.no.hang
            #expect(noHang.rawValue != 0)
        }
    }

    extension ISO.`9945`.Kernel.Process.Wait.Test.Unit {
        @Test
        func `Result is Sendable`() {
            let result: any Sendable = ISO.`9945`.Kernel.Process.Wait.Result(
                pid: ISO.`9945`.Kernel.Process.ID(1),
                status: ISO.`9945`.Kernel.Process.Status(rawValue: 0)
            )
            #expect(result is ISO.`9945`.Kernel.Process.Wait.Result)
        }

        @Test
        func `Result is Equatable`() {
            let result1 = ISO.`9945`.Kernel.Process.Wait.Result(
                pid: ISO.`9945`.Kernel.Process.ID(42),
                status: ISO.`9945`.Kernel.Process.Status(rawValue: 0)
            )
            let result2 = ISO.`9945`.Kernel.Process.Wait.Result(
                pid: ISO.`9945`.Kernel.Process.ID(42),
                status: ISO.`9945`.Kernel.Process.Status(rawValue: 0)
            )
            let result3 = ISO.`9945`.Kernel.Process.Wait.Result(
                pid: ISO.`9945`.Kernel.Process.ID(99),
                status: ISO.`9945`.Kernel.Process.Status(rawValue: 0)
            )

            #expect(result1 == result2)
            #expect(result1 != result3)
        }
    }

    extension ISO.`9945`.Kernel.Process.Wait.Test.Integration {
        @Test(.timeLimit(.minutes(1)))
        func `wait(.process) collects specific child status`() throws {

            let childPID = try POSIXTestHelper.spawn("exit", "99")

            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(childPID))
            #expect(result != nil)
            #expect(result?.pid == childPID)
            #expect(result?.status.exit.code == 99)
        }

        @Test(.timeLimit(.minutes(1)))
        func `wait(.process(id)) waits for specific child`() throws {

            let child = try POSIXTestHelper.spawn("exit", "77")

            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            #expect(result?.pid == child)
            #expect(result?.status.exit.code == 77)
        }

        @Test(.timeLimit(.minutes(1)))
        func `wait with no.hang returns nil when child exists but is not reportable`() throws {

            let child = try POSIXTestHelper.spawn("stop-exit", "42")

            var collected = false
            defer {
                if !collected { POSIXTestHelper.kill(child) }
            }

            guard
                let stopped = try POSIXTestHelper.wait(child, options: [.untraced])
            else {
                Issue.record("Child did not stop or exit within the limit")
                return
            }
            #expect(stopped.pid == child, "Should observe child stop")
            guard stopped.status.stopped else {
                collected = true
                Issue.record("Child ended instead of stopping: \(stopped.status)")
                return
            }

            let noHang = try ISO.`9945`.Kernel.Process.Wait.wait(
                .process(child),
                options: [.no.hang]
            )
            #expect(noHang == nil, "WNOHANG should return nil for stopped (non-reportable) child")

            try ISO.`9945`.Kernel.Signal.Send.toProcess(.continue, pid: child)

            guard let exited = try POSIXTestHelper.wait(child) else {
                Issue.record("Child did not exit within the limit after SIGCONT")
                return
            }
            collected = true
            #expect(exited.pid == child)
            #expect(exited.status.exit.code == 42)
        }

        @Test(.timeLimit(.minutes(1)))
        func `ECHILD when no children exist`() throws {

            let child = try POSIXTestHelper.spawn("exit", "0")

            _ = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))

            do throws(ISO.`9945`.Kernel.Process.Error) {
                _ = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
                Issue.record("Expected ECHILD error")
            } catch {
                #expect(error.semantic == .noSuchProcess)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `exit(of:) sees the end of a child and leaves it to be collected`() throws {

            let child = try POSIXTestHelper.spawn("exit", "21")

            #expect(try ISO.`9945`.Kernel.Process.Wait.exit(of: child))
            #expect(try ISO.`9945`.Kernel.Process.Wait.exit(of: child, options: .no.hang))

            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            #expect(result?.status.exit.code == 21)
        }

        @Test(.timeLimit(.minutes(1)))
        func `status classification matches exited`() throws {

            let child = try POSIXTestHelper.spawn("exit", "55")

            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            #expect(result != nil)
            if case .exited(let code) = result?.status.classification {
                #expect(code == 55)
            } else {
                Issue.record("Expected .exited classification")
            }
        }
    }

#endif
