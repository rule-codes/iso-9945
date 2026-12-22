import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

enum `ISO.9945.Kernel.Group.Real Tests` {}

extension `ISO.9945.Kernel.Group.Real Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Kernel.Group.Real Tests`.Test.Unit {
    @Test
    func `POSIX.1-2024 getgid returns the real group ID of the calling process`() {
        #expect(ISO.`9945`.Kernel.Group.Real.id() == ISO.`9945`.Kernel.Group.ID(getgid()))
    }
}
