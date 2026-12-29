import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

@testable import ISO_9945_Kernel_Identity

@Suite
struct `ISO 9945.Kernel.Database.Entry Tests` {

    @Test
    func `the fields a user record leaves out are empty`() {
        var record = unsafe passwd()
        unsafe record.pw_uid = 7
        unsafe record.pw_gid = 8
        let entry = unsafe ISO.`9945`.Kernel.User.Database.Entry(record)

        #expect(entry.uid == 7)
        #expect(entry.gid == 8)
        #expect(entry.name.isEmpty)
        #expect(entry.home.isEmpty)
        #expect(entry.shell.isEmpty)
    }

    @Test
    func `a group record without a name or a member list has neither`() {
        var record = unsafe group()
        unsafe record.gr_gid = 9
        let entry = unsafe ISO.`9945`.Kernel.Group.Database.Entry(record)

        #expect(entry.gid == 9)
        #expect(entry.name.isEmpty)
        #expect(entry.members.isEmpty)
    }

    @Test
    func `a failed call is the lookup's error`() {
        #expect(throws: ISO.`9945`.Kernel.User.Database.Error.lookup(.posix(EIO))) {
            try unsafe ISO.`9945`.Kernel.User.Database.lookup { _, _, _, _ in EIO }
        }
        #expect(throws: ISO.`9945`.Kernel.Group.Database.Error.lookup(.posix(EIO))) {
            try unsafe ISO.`9945`.Kernel.Group.Database.lookup { _, _, _, _ in EIO }
        }
    }

    @Test
    func `every member of a group is listed in order`() {
        let texts: [Swift::String] = ["staff", "ada", "grace"]
        let names: [UnsafeMutablePointer<CChar>?] = unsafe texts.map { unsafe strdup($0) }
        defer { for unsafe name in unsafe names { unsafe free(name) } }
        var members: [UnsafeMutablePointer<CChar>?] = unsafe [names[1], names[2], nil]

        let entry = members.withUnsafeMutableBufferPointer { list in
            var record = unsafe group()
            unsafe record.gr_name = names[0]
            unsafe record.gr_mem = list.baseAddress
            return unsafe ISO.`9945`.Kernel.Group.Database.Entry(record)
        }

        #expect(entry.name == "staff")
        #expect(entry.members == ["ada", "grace"])
    }
}
