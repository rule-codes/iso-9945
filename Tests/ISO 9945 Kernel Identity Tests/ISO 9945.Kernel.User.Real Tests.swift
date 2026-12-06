import ISO_9945_Kernel_Test_Support
import Testing

#if canImport(Darwin)
    import Darwin
#elseif canImport(Glibc)
    import Glibc
#elseif canImport(Musl)
    import Musl
#endif

enum `ISO.9945.Kernel.User.Real Tests` {}

extension `ISO.9945.Kernel.User.Real Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Kernel.User.Real Tests`.Test.Unit {
    @Test
    func `POSIX.1-2024 getuid returns the real user ID of the calling process`() {
        #expect(ISO.`9945`.Kernel.User.Real.id() == ISO.`9945`.Kernel.User.ID(getuid()))
    }
}
