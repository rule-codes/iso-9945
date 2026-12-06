import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.Socket.Shutdown.How Tests` {}

extension `ISO.9945.Kernel.Socket.Shutdown.How Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.How Tests`.Test.Unit {

    @Test
    func `read case has rawValue 0`() {
        let how = ISO.`9945`.Kernel.Socket.Shutdown.How.read
        #expect(how.rawValue == 0)
    }

    @Test
    func `write case has rawValue 1`() {
        let how = ISO.`9945`.Kernel.Socket.Shutdown.How.write
        #expect(how.rawValue == 1)
    }

    @Test
    func `both case has rawValue 2`() {
        let how = ISO.`9945`.Kernel.Socket.Shutdown.How.both
        #expect(how.rawValue == 2)
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.How Tests`.Test.Unit {
    @Test
    func `How is Sendable`() {
        let value: any Sendable = ISO.`9945`.Kernel.Socket.Shutdown.How.read
        #expect(value is ISO.`9945`.Kernel.Socket.Shutdown.How)
    }

    @Test
    func `How is Equatable`() {
        #expect(
            ISO.`9945`.Kernel.Socket.Shutdown.How.read == ISO.`9945`.Kernel.Socket.Shutdown.How.read
        )
        #expect(
            ISO.`9945`.Kernel.Socket.Shutdown.How.read != ISO.`9945`.Kernel.Socket.Shutdown.How.write
        )
    }

    @Test
    func `How is Hashable`() {
        var set = Set<ISO.`9945`.Kernel.Socket.Shutdown.How>()
        set.insert(.read)
        set.insert(.write)
        set.insert(.both)
        set.insert(.read)
        #expect(set.count == 3)
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.How Tests`.Test.Unit {
    @Test
    func `How from rawValue 0 is read`() {
        let how = ISO.`9945`.Kernel.Socket.Shutdown.How(rawValue: 0)
        #expect(how == .read)
    }

    @Test
    func `How from rawValue 1 is write`() {
        let how = ISO.`9945`.Kernel.Socket.Shutdown.How(rawValue: 1)
        #expect(how == .write)
    }

    @Test
    func `How from rawValue 2 is both`() {
        let how = ISO.`9945`.Kernel.Socket.Shutdown.How(rawValue: 2)
        #expect(how == .both)
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.How Tests`.Test.`Edge Case` {
    @Test
    func `How from invalid rawValue is nil`() {
        let how = ISO.`9945`.Kernel.Socket.Shutdown.How(rawValue: 99)
        #expect(how == nil)
    }

    @Test
    func `All cases are distinct`() {
        let cases: [ISO.`9945`.Kernel.Socket.Shutdown.How] = [.read, .write, .both]
        let rawValues = cases.map(\.rawValue)
        let uniqueRawValues = Set(rawValues)
        #expect(uniqueRawValues.count == cases.count)
    }
}
