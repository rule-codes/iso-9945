import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.File.Stats.Kind.Device Tests` {}

extension `ISO.9945.Kernel.File.Stats.Kind.Device Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.File.Stats.Kind.Device Tests`.Test.Unit {
    @Test
    func `block case exists`() {
        let device = ISO.`9945`.Kernel.File.Stats.Kind.Device.block
        if case .block = device {

        } else {
            Issue.record("Expected .block case")
        }
    }

    @Test
    func `character case exists`() {
        let device = ISO.`9945`.Kernel.File.Stats.Kind.Device.character
        if case .character = device {

        } else {
            Issue.record("Expected .character case")
        }
    }
}

extension `ISO.9945.Kernel.File.Stats.Kind.Device Tests`.Test.Unit {
    @Test
    func `Device is Sendable`() {
        let device: any Sendable = ISO.`9945`.Kernel.File.Stats.Kind.Device.block
        #expect(device is ISO.`9945`.Kernel.File.Stats.Kind.Device)
    }

    @Test
    func `Device is Equatable`() {
        let a = ISO.`9945`.Kernel.File.Stats.Kind.Device.block
        let b = ISO.`9945`.Kernel.File.Stats.Kind.Device.block
        let c = ISO.`9945`.Kernel.File.Stats.Kind.Device.character
        #expect(a == b)
        #expect(a != c)
    }

    @Test
    func `Device is Hashable`() {
        var set = Set<ISO.`9945`.Kernel.File.Stats.Kind.Device>()
        set.insert(.block)
        set.insert(.character)
        set.insert(.block)
        #expect(set.count == 2)
    }
}

extension `ISO.9945.Kernel.File.Stats.Kind.Device Tests`.Test.`Edge Case` {
    @Test
    func `block and character are distinct`() {
        let block = ISO.`9945`.Kernel.File.Stats.Kind.Device.block
        let character = ISO.`9945`.Kernel.File.Stats.Kind.Device.character
        #expect(block != character)
    }
}
