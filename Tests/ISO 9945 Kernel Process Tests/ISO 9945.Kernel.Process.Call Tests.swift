import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

private typealias Process = ISO.`9945`.Kernel.Process

@Suite
struct `ISO 9945.Kernel.Process.Call Tests` {
    #if !os(macOS)
        @Test(.hang)
        func `a forked child ends with its status`() throws {
            switch try Process.Fork.fork() {
            case .child:
                Process.Exit.now(7)

            case .parent(let child):
                let result = try Process.Wait.wait(.process(child))
                #expect(result?.status.exit.code == 7)
            }
        }
    #endif

    @Test
    func `executing a missing file is refused`() {
        let argv: [UnsafePointer<CChar>?] = unsafe [nil]
        #expect(throws: Process.Error.self) {
            try argv.withUnsafeBufferPointer { arguments throws(Process.Error) in
                try "/iso-9945-missing".withCString { path throws(Process.Error) in
                    try unsafe Process.Execute.execve(
                        path: path,
                        argv: arguments.baseAddress!,
                        envp: arguments.baseAddress!
                    )
                }
            }
        }
    }

    @Test
    func `the group of a process that does not exist cannot be set`() {
        #expect(throws: Process.Error.self) {
            try Process.Group.set(.id(Process.ID(Int32.max)), to: .same)
        }
    }

    #if os(macOS) || os(Linux)
        @Test(.hang)
        func `a session is created, or refused to a group leader`() async {
            await #expect(processExitsWith: .success) {
                do throws(Process.Error) {
                    let session = try Process.Session.create()
                    #expect(try Process.Session.id(of: .current) == session)
                } catch {
                    #expect(Process.Group.ID.current.underlying == getpid())
                }
            }
        }
    #endif
}
