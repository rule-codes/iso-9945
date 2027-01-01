import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@testable import ISO_9945_Kernel_Identity

@Suite
struct `ISO 9945.Kernel.User.Login Tests` {

    private typealias Login = ISO.`9945`.Kernel.User.Login

    @Test
    func `a name longer than the first buffer is read whole`() throws {
        let long = Swift::String(repeating: "a", count: 300)
        let name = try unsafe Login.name { buffer, count in
            guard count > 300 else { return ERANGE }
            long.withCString { text in _ = unsafe strcpy(buffer, text) }
            return 0
        }

        #expect(name == long)
    }

    #if canImport(Glibc)
        @Test(.hang, .enabled(if: geteuid() == 0))
        func `the name is that of the user who logged in`() async {
            await #expect(processExitsWith: .success) {
                let child = Glibc.fork()
                guard child == 0 else {
                    var status: Int32 = 0
                    #expect(unsafe waitpid(child, &status, 0) == child)
                    #expect(status == 0)
                    return
                }
                let login = unsafe open("/proc/self/loginuid", O_WRONLY)
                guard login >= 0, unsafe write(login, "0", 1) == 1 else { _exit(0) }

                do {
                    let name = try ISO.`9945`.Kernel.User.Login.name()
                    let user = try ISO.`9945`.Kernel.User.Database.find(uid: 0)
                    _exit(name != nil && name == user?.name ? 0 : 1)
                } catch {
                    _exit(2)
                }
            }
        }
    #endif

    @Test(arguments: [ENXIO, ENOTTY, ENOENT])
    func `a process without a login has no name`(number: Int32) throws {
        #expect(try unsafe Login.name { _, _ in number } == nil)
    }

    @Test
    func `any other error is the lookup's`() {
        #expect(throws: ISO.`9945`.Kernel.User.Login.Error.lookup(.posix(EMFILE))) {
            try unsafe Login.name { _, _ in EMFILE }
        }
    }
}
