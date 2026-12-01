import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

@testable import ISO_9945_Kernel

enum `ISO.9945.Kernel.Link Tests` {}

extension `ISO.9945.Kernel.Link Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Link Tests`.Test.Unit {
    @Test
    func `Link.Count zero constant`() {
        let zero = ISO.`9945`.Kernel.Link.Count.zero
        #expect(zero == 0)
    }
}

extension `ISO.9945.Kernel.Link Tests`.Test.Unit {
    @Test
    func `Link.Count is Sendable`() {
        let value: any Sendable = ISO.`9945`.Kernel.Link.Count.zero
        #expect(value is ISO.`9945`.Kernel.Link.Count)
    }

    @Test
    func `Link.Count is Equatable`() {
        let a: ISO.`9945`.Kernel.Link.Count = 1
        let b: ISO.`9945`.Kernel.Link.Count = 1
        let c: ISO.`9945`.Kernel.Link.Count = 2
        #expect(a == b)
        #expect(a != c)
    }

    @Test
    func `Link.Count is Hashable`() {
        let c0 = ISO.`9945`.Kernel.Link.Count.zero
        let c1: ISO.`9945`.Kernel.Link.Count = 1
        var set = Set<ISO.`9945`.Kernel.Link.Count>()
        set.insert(c0)
        set.insert(c1)
        set.insert(c0)
        #expect(set.count == 2)
    }
}

extension `ISO.9945.Kernel.Link Tests`.Test.Unit {
    @Test
    func `Link.Error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.Link.Error.notFound
        #expect(error is ISO.`9945`.Kernel.Link.Error)
    }

    @Test
    func `Link.Error cases are distinct`() {
        let cases: [ISO.`9945`.Kernel.Link.Error] = [
            .notFound, .permission, .exists, .crossDevice,
            .isDirectory, .notDirectory, .readOnly, .tooManyLinks,
            .noSpace, .loop, .nameTooLong,
        ]
        (0..<cases.count).forEach { i in
            ((i + 1)..<cases.count).forEach { j in
                #expect(cases[i] != cases[j])
            }
        }
    }
}

extension `ISO.9945.Kernel.Link Tests`.Test.`Edge Case` {
    @Test
    func `Link.Error descriptions are non-empty`() {
        let cases: [ISO.`9945`.Kernel.Link.Error] = [
            .notFound, .permission, .exists, .crossDevice,
            .isDirectory, .notDirectory, .readOnly, .tooManyLinks,
            .noSpace, .loop, .nameTooLong,
        ]
        for error in cases {
            let description = Swift::String(describing: error)
            #expect(!description.isEmpty)
        }
    }
}
