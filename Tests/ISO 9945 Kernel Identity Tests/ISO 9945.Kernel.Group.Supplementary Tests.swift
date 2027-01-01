import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Standard_Library_Extensions_Test_Support
import Tagged
import Testing

@testable import ISO_9945_Kernel_Identity

enum `ISO.9945.Kernel.Group.Supplementary Tests` {}

extension `ISO.9945.Kernel.Group.Supplementary Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Kernel.Group.Supplementary Tests`.Test.Unit {

    #if os(Linux)
        @Test(.hang, .enabled(if: geteuid() == 0))
        func `the groups a privileged process takes are its supplementary groups`() async {
            await #expect(processExitsWith: .success) {
                let taken: [gid_t] = [4, 27]
                try #require(unsafe setgroups(taken.count, taken) == 0)
                #expect(try ISO.`9945`.Kernel.Group.Supplementary.get().map(\.underlying) == taken)
            }
        }
    #endif

    @Test
    func `a count the system does not take is its error`() {
        #expect(throws: Error::Error.self) {
            _ = try ISO.`9945`.Kernel.Group.Supplementary.read(-1)
        }
    }

    @Test
    func `POSIX.1-2024 getgroups returns the supplementary group IDs of the calling process`() throws {
        let count = getgroups(0, nil)
        try #require(count >= 0)
        var expected = [gid_t](repeating: 0, count: Int(count))
        let filled = unsafe getgroups(count, &expected)
        try #require(filled >= 0)
        let groups = try ISO.`9945`.Kernel.Group.Supplementary.get()
        #expect(Set(groups) == Set(expected.prefix(Int(filled)).map { ISO.`9945`.Kernel.Group.ID($0) }))
    }
}
