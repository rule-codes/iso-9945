import ISO_9945_Kernel_Test_Support
import Testing

enum `ISO.9945.Kernel.Process.ID Tests` {}

extension `ISO.9945.Kernel.Process.ID Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Kernel.Process.ID Tests`.Test.Unit {
    @Test func `description formats as raw value`() {
        #expect(ISO.`9945`.Kernel.Process.ID(42).description == "42")
    }

    @Test func `description formats zero correctly`() {
        #expect(ISO.`9945`.Kernel.Process.ID(0).description == "0")
    }

    @Test func `description formats init process correctly`() {
        #expect(ISO.`9945`.Kernel.Process.ID.`init`.description == "1")
    }

    @Test func `description formats large value correctly`() {
        #expect(ISO.`9945`.Kernel.Process.ID(32767).description == "32767")
    }
}
