import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

private typealias Kernel = ISO.`9945`.Kernel

@Suite(.enabled(if: unsafe getenv("GITHUB_ACTIONS") != nil))
struct `ISO 9945.Kernel.Identity.Set Tests` {
    @Test
    func `the process keeps the user ids it sets to their own values`() throws {
        let real = Kernel.User.Real.id()
        let effective = Kernel.User.Effective.id()
        try Kernel.User.Real.set(real)
        try Kernel.User.Effective.set(effective)
        #expect(Kernel.User.Real.id() == real)
        #expect(Kernel.User.Effective.id() == effective)
    }

    @Test
    func `the process keeps the group ids it sets to their own values`() throws {
        let real = Kernel.Group.Real.id()
        let effective = Kernel.Group.Effective.id()
        try Kernel.Group.Real.set(real)
        try Kernel.Group.Effective.set(effective)
        #expect(Kernel.Group.Real.id() == real)
        #expect(Kernel.Group.Effective.id() == effective)
    }
}
