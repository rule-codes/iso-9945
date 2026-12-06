import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.File.Stats.Kind.Link Tests` {}

extension `ISO.9945.Kernel.File.Stats.Kind.Link Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Kernel.File.Stats.Kind.Link Tests`.Test.Unit {
    @Test
    func `symbolic case matches`() {
        let link = ISO.`9945`.Kernel.File.Stats.Kind.Link.symbolic
        if case .symbolic = link {

        } else {
            Issue.record("Expected .symbolic case")
        }
    }

    @Test
    func `Link is Hashable`() {
        var set = Set<ISO.`9945`.Kernel.File.Stats.Kind.Link>()
        set.insert(.symbolic)
        set.insert(.symbolic)
        #expect(set.count == 1)
    }
}
