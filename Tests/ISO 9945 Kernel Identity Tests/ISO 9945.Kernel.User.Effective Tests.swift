import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

enum `ISO.9945.Kernel.User.Effective Tests` {}

extension `ISO.9945.Kernel.User.Effective Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Kernel.User.Effective Tests`.Test.Unit {
    @Test
    func `POSIX.1-2024 geteuid returns the effective user ID of the calling process`() {
        #expect(ISO.`9945`.Kernel.User.Effective.id() == ISO.`9945`.Kernel.User.ID(geteuid()))
    }
}
