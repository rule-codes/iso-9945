import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

enum `ISO.9945.Kernel.Permission.Error Tests` {}

extension `ISO.9945.Kernel.Permission.Error Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Permission.Error Tests`.Test.Unit {
    @Test
    func `forbidden case exists`() {
        let error = ISO.`9945`.Kernel.Permission.Error.forbidden
        if case .forbidden = error {

        } else {
            Issue.record("Expected .forbidden case")
        }
    }

    @Test
    func `notPermitted case exists`() {
        let error = ISO.`9945`.Kernel.Permission.Error.notPermitted
        if case .notPermitted = error {

        } else {
            Issue.record("Expected .notPermitted case")
        }
    }

    @Test
    func `readOnlyFilesystem case exists`() {
        let error = ISO.`9945`.Kernel.Permission.Error.readOnlyFilesystem
        if case .readOnlyFilesystem = error {

        } else {
            Issue.record("Expected .readOnlyFilesystem case")
        }
    }

    @Test
    func `all cases are distinct`() {
        let forbidden = ISO.`9945`.Kernel.Permission.Error.forbidden
        let notPermitted = ISO.`9945`.Kernel.Permission.Error.notPermitted
        let readOnly = ISO.`9945`.Kernel.Permission.Error.readOnlyFilesystem

        #expect(forbidden != notPermitted)
        #expect(forbidden != readOnly)
        #expect(notPermitted != readOnly)
    }

    @Test
    func `Permission.Error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.Permission.Error.forbidden
        #expect(error is ISO.`9945`.Kernel.Permission.Error)
    }

    @Test
    func `Permission.Error is Sendable`() {
        let error: any Sendable = ISO.`9945`.Kernel.Permission.Error.forbidden
        #expect(error is ISO.`9945`.Kernel.Permission.Error)
    }

    @Test
    func `Permission.Error is Equatable`() {
        let a = ISO.`9945`.Kernel.Permission.Error.forbidden
        let b = ISO.`9945`.Kernel.Permission.Error.forbidden
        let c = ISO.`9945`.Kernel.Permission.Error.notPermitted

        #expect(a == b)
        #expect(a != c)
    }

    @Test
    func `Permission.Error is Hashable`() {
        var set = Set<ISO.`9945`.Kernel.Permission.Error>()
        set.insert(.forbidden)
        set.insert(.notPermitted)
        set.insert(.readOnlyFilesystem)
        set.insert(.forbidden)

        #expect(set.count == 3)
        #expect(set.contains(.forbidden))
        #expect(set.contains(.notPermitted))
        #expect(set.contains(.readOnlyFilesystem))
    }

    @Test
    func `forbidden description is meaningful`() {
        let error = ISO.`9945`.Kernel.Permission.Error.forbidden
        #expect(error.description == "permission denied")
    }

    @Test
    func `notPermitted description is meaningful`() {
        let error = ISO.`9945`.Kernel.Permission.Error.notPermitted
        #expect(error.description == "operation not permitted")
    }

    @Test
    func `readOnlyFilesystem description is meaningful`() {
        let error = ISO.`9945`.Kernel.Permission.Error.readOnlyFilesystem
        #expect(error.description == "read-only filesystem")
    }
}

extension `ISO.9945.Kernel.Permission.Error Tests`.Test.Unit {
    @Test
    func `CustomStringConvertible works for all cases`() {
        let cases: [ISO.`9945`.Kernel.Permission.Error] = [
            .forbidden, .notPermitted, .readOnlyFilesystem,
        ]

        for error in cases {
            let description = Swift::String(describing: error)
            #expect(!description.isEmpty, "Description should not be empty for \(error)")
        }
    }
}
