import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.IO.Blocking.Error Tests` {}

extension `ISO.9945.Kernel.IO.Blocking.Error Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.IO.Blocking.Error Tests`.Test.Unit {
    @Test
    func `wouldBlock case exists`() {
        let error = ISO.`9945`.Kernel.IO.Blocking.Error.wouldBlock
        if case .wouldBlock = error {

        } else {
            Issue.record("Expected .wouldBlock case")
        }
    }
}

extension `ISO.9945.Kernel.IO.Blocking.Error Tests`.Test.Unit {
    @Test
    func `wouldBlock description`() {
        let error = ISO.`9945`.Kernel.IO.Blocking.Error.wouldBlock
        #expect(error.description == "operation would block")
    }
}

extension `ISO.9945.Kernel.IO.Blocking.Error Tests`.Test.Unit {
    @Test
    func `Error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.IO.Blocking.Error.wouldBlock
        #expect(error is ISO.`9945`.Kernel.IO.Blocking.Error)
    }

    @Test
    func `Error is Sendable`() {
        let error: any Sendable = ISO.`9945`.Kernel.IO.Blocking.Error.wouldBlock
        #expect(error is ISO.`9945`.Kernel.IO.Blocking.Error)
    }

    @Test
    func `Error is Equatable`() {
        let a = ISO.`9945`.Kernel.IO.Blocking.Error.wouldBlock
        let b = ISO.`9945`.Kernel.IO.Blocking.Error.wouldBlock
        #expect(a == b)
    }

    @Test
    func `Error is Hashable`() {
        var set = Set<ISO.`9945`.Kernel.IO.Blocking.Error>()
        set.insert(.wouldBlock)
        set.insert(.wouldBlock)
        #expect(set.count == 1)
    }
}
