#if os(Linux)
    import Error
    import Glibc
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_Identity
    import Tagged
    import Testing

    private typealias Kernel = ISO.`9945`.Kernel

    @Suite
    struct `ISO 9945.Kernel.Identity.Read Tests` {
        @Test
        func `the user and group databases are searched by name and number`() throws {
            let user = try #require(try Kernel.User.Database.find(uid: .init(_unchecked: getuid())))
            let named = try #require(try Kernel.User.Database.find(name: user.name))
            #expect(named.uid == user.uid)
            let group = try #require(try Kernel.Group.Database.find(gid: user.gid))
            #expect(try Kernel.Group.Database.find(name: group.name)?.gid == group.gid)
            _ = try Kernel.Group.Supplementary.get()
            do throws(Kernel.User.Login.Error) {
                _ = try Kernel.User.Login.name()
            } catch {
                #expect(!error.description.isEmpty)
            }
        }

        @Test
        func `lookup errors describe their code`() {
            let code = Error::Error.Code.EIO
            #expect(!Kernel.User.Database.Error.lookup(code).description.isEmpty)
            #expect(!Kernel.Group.Database.Error.lookup(code).description.isEmpty)
            #expect(!Kernel.User.Login.Error.lookup(code).description.isEmpty)
        }
    }
#endif
