#if os(macOS)

    import Standard_Library_Extensions_Test_Support
    import Testing
    import Tagged
    import ISO_9945_Kernel_Test_Support
    import Path
    import Error

    extension ISO.`9945`.Kernel.Process.Group {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension ISO.`9945`.Kernel.Process.Group.Test.Unit {
        @Test
        func `Group.ID is type alias for Tagged`() {
            let id = ISO.`9945`.Kernel.Process.Group.ID(_unchecked: 123)
            #expect(id.underlying == 123)
        }

        @Test
        func `Group.Process cases are distinct`() {
            let pid = ISO.`9945`.Kernel.Process.ID(42)
            #expect(
                ISO.`9945`.Kernel.Process.Group.Process.current
                    != ISO.`9945`.Kernel.Process.Group.Process.id(pid)
            )
        }

        @Test
        func `Group.Target cases are distinct`() {
            let pgid = ISO.`9945`.Kernel.Process.Group.ID(_unchecked: 42)
            #expect(
                ISO.`9945`.Kernel.Process.Group.Target.same
                    != ISO.`9945`.Kernel.Process.Group.Target.id(pgid)
            )
        }
    }

    extension ISO.`9945`.Kernel.Process.Group.Test.Integration {
        @Test
        func `getpgid returns current process group`() throws {
            let currentPID = ISO.`9945`.Kernel.Process.ID.current
            let pgid = try ISO.`9945`.Kernel.Process.Group.id(of: currentPID)
            #expect(pgid.underlying > 0)
        }

        @Test(.hang)
        func `spawned child can create new process group with setpgid(0,0)`() throws {
            let child = try POSIXTestHelper.spawn("become-group-leader")
            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            #expect(result?.status.exit.code == 0, "Child should become process group leader")
        }

        @Test(.hang)
        func `setpgid with explicit IDs works`() throws {
            let child = try POSIXTestHelper.spawn("setpgid-explicit")
            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
            #expect(result?.status.exit.code == 0, "setpgid with explicit IDs should work")
        }

        @Test
        func `getpgid for nonexistent process throws ESRCH`() throws {
            let unlikelyPID = ISO.`9945`.Kernel.Process.ID(999999)
            do throws(ISO.`9945`.Kernel.Process.Error) {
                _ = try ISO.`9945`.Kernel.Process.Group.id(of: unlikelyPID)
                Issue.record("Expected ESRCH error")
            } catch {
                #expect(error.semantic == .noSuchProcess)
            }
        }
    }

#endif
