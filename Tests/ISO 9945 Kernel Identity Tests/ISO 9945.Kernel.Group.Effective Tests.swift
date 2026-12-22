import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

enum `ISO.9945.Kernel.Group.Effective Tests` {}

extension `ISO.9945.Kernel.Group.Effective Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Kernel.Group.Effective Tests`.Test.Unit {
    @Test
    func `POSIX.1-2024 getegid returns the effective group ID of the calling process`() {
        #expect(ISO.`9945`.Kernel.Group.Effective.id() == ISO.`9945`.Kernel.Group.ID(getegid()))
    }
}
