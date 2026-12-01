import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

@testable import ISO_9945_Kernel

enum `ISO.9945.Kernel.Storage.Error Tests` {}

extension `ISO.9945.Kernel.Storage.Error Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Storage.Error Tests`.Test.Unit {

    @Test
    func `exhausted case exists`() {
        let error = ISO.`9945`.Kernel.Storage.Error.exhausted
        if case .exhausted = error {

        } else {
            Issue.record("Expected .exhausted case")
        }
    }

    @Test
    func `quota case exists`() {
        let error = ISO.`9945`.Kernel.Storage.Error.quota
        if case .quota = error {

        } else {
            Issue.record("Expected .quota case")
        }
    }
}

extension `ISO.9945.Kernel.Storage.Error Tests`.Test.Unit {
    @Test
    func `Error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.Storage.Error.exhausted
        #expect(error is ISO.`9945`.Kernel.Storage.Error)
    }

    @Test
    func `Error is Sendable`() {
        let value: any Sendable = ISO.`9945`.Kernel.Storage.Error.exhausted
        #expect(value is ISO.`9945`.Kernel.Storage.Error)
    }

    @Test
    func `Error is Equatable`() {
        let a = ISO.`9945`.Kernel.Storage.Error.exhausted
        let b = ISO.`9945`.Kernel.Storage.Error.exhausted
        let c = ISO.`9945`.Kernel.Storage.Error.quota
        #expect(a == b)
        #expect(a != c)
    }

    @Test
    func `Error is Hashable`() {
        var set = Set<ISO.`9945`.Kernel.Storage.Error>()
        set.insert(.exhausted)
        set.insert(.quota)
        set.insert(.exhausted)
        #expect(set.count == 2)
    }
}

extension `ISO.9945.Kernel.Storage.Error Tests`.Test.Unit {
    @Test
    func `exhausted description`() {
        let error = ISO.`9945`.Kernel.Storage.Error.exhausted
        #expect(error.description == "no space left on device")
    }

    @Test
    func `quota description`() {
        let error = ISO.`9945`.Kernel.Storage.Error.quota
        #expect(error.description == "disk quota exceeded")
    }
}

extension `ISO.9945.Kernel.Storage.Error Tests`.Test.`Edge Case` {
    @Test
    func `All cases are distinct`() {
        let cases: [ISO.`9945`.Kernel.Storage.Error] = [.exhausted, .quota]
        let uniqueCases = Set(cases)
        #expect(uniqueCases.count == cases.count)
    }

    @Test
    func `CustomStringConvertible works for all cases`() {
        let cases: [ISO.`9945`.Kernel.Storage.Error] = [.exhausted, .quota]
        for error in cases {
            let description = Swift::String(describing: error)
            #expect(!description.isEmpty)
        }
    }
}
