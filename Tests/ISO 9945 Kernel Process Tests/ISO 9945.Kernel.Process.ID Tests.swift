import Error
import ISO_9945_Kernel_Test_Support
import Path
import Standard_Library_Extensions_Test_Support
import Tagged
import Testing

enum `ISO 9945.Kernel.Process.ID Tests` {}

extension `ISO 9945.Kernel.Process.ID Tests` {
    @Suite
    struct `Process ID Parent Tests` {
        @Test
        func `parent returns positive PID`() {
            let parent = ISO.`9945`.Kernel.Process.ID.parent
            #expect(parent.rawValue > 0)
        }

        @Test(.hang)
        func `spawned child's parent matches spawner's current`() throws {
            #if os(macOS)
                let ourPID = ISO.`9945`.Kernel.Process.ID.current

                let child = try POSIXTestHelper.spawn("verify-parent", "\(ourPID.rawValue)")

                let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(child))
                #expect(result?.status.exit.code == 0, "Child's parent should match spawner's PID")
            #endif
        }
    }
}

extension `ISO 9945.Kernel.Process.ID Tests` {
    @Suite
    struct `Process Exists Tests` {
        @Test
        func `the current process exists, and an unused ID does not`() {
            #expect(ISO.`9945`.Kernel.Process.Kill.exists(.current))
            #expect(ISO.`9945`.Kernel.Process.Kill.exists(.parent))
            #expect(!ISO.`9945`.Kernel.Process.Kill.exists(ISO.`9945`.Kernel.Process.ID(Int32.max)))
        }
    }
}
