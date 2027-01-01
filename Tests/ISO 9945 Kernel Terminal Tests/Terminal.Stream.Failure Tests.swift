#if Terminal && os(Linux)
    import Error
    import Glibc
    import ISO_9945_Kernel_Terminal
    import ISO_9945_Kernel_Test_Support
    import Terminal
    import Standard_Library_Extensions_Test_Support
    import Testing

    typealias Kernel = ISO.`9945`.Kernel

    private let setPipeSize: Int32 = 1031

    @Suite(.hang)
    struct `Terminal.Stream.Failure Tests` {
        static func replaceInput(_ descriptor: Int32) {
            precondition(descriptor >= 0 && dup2(descriptor, 0) == 0)
        }

        static func pipe() -> (read: Int32, write: Int32) {
            var ends: [Int32] = [-1, -1]
            precondition(unsafe Glibc.pipe(&ends) == 0)
            return (ends[0], ends[1])
        }

        static func readByte() throws(Kernel.IO.Read.Error) -> Cardinal {
            var byte: UInt8 = 0
            return try withUnsafeMutableBytes(of: &byte) { buffer throws(Kernel.IO.Read.Error) in
                try unsafe Terminal.Stream.stdin.read(into: buffer)
            }
        }

        @Test
        func `a refused read says whether the descriptor, the wait or the file is the cause`() async {
            await #expect(processExitsWith: .success) {
                let ends = `Terminal.Stream.Failure Tests`.pipe()
                precondition(fcntl(ends.read, F_SETFL, O_NONBLOCK) == 0)
                `Terminal.Stream.Failure Tests`.replaceInput(ends.read)
                #expect(throws: Kernel.IO.Read.Error.blocking(.wouldBlock)) {
                    try `Terminal.Stream.Failure Tests`.readByte()
                }
                `Terminal.Stream.Failure Tests`.replaceInput(unsafe open("/", O_RDONLY))
                #expect(throws: Kernel.IO.Read.Error.platform(.init(code: .posix(EISDIR)))) {
                    try `Terminal.Stream.Failure Tests`.readByte()
                }
                close(0)
                #expect(throws: Kernel.IO.Read.Error.handle(.invalid)) {
                    try `Terminal.Stream.Failure Tests`.readByte()
                }
            }
        }

        @Test
        func `a refused write says whether the descriptor or the file is the cause`() async {
            await #expect(processExitsWith: .success) {
                `Terminal.Stream.Failure Tests`.replaceInput(unsafe open("/dev/full", O_WRONLY))
                #expect(throws: Kernel.IO.Write.Error.platform(.init(code: .posix(ENOSPC)))) {
                    try Terminal.Stream.stdin.write([Byte(0x61)])
                }
                `Terminal.Stream.Failure Tests`.replaceInput(`Terminal.Stream.Failure Tests`.pipe().read)
                #expect(throws: Kernel.IO.Write.Error.handle(.invalid)) {
                    try Terminal.Stream.stdin.write([Byte(0x61)])
                }
            }
        }

        @Test
        func `writing nothing writes no bytes, also without memory`() async {
            await #expect(processExitsWith: .success) {
                close(0)
                let written = try Terminal.Stream.stdin.write([])
                #expect(written == 0)
                let empty = unsafe UnsafeRawBufferPointer(start: nil, count: 0)
                #expect(try unsafe Kernel.IO.Write.write(.stdin, from: empty) == 0)
            }
        }

        @Test
        func `more bytes than a pipe holds are all written, in order`() async {
            await #expect(processExitsWith: .success) {
                let ends = `Terminal.Stream.Failure Tests`.pipe()
                precondition(fcntl(ends.write, setPipeSize, 4096) == 4096)
                `Terminal.Stream.Failure Tests`.replaceInput(ends.write)
                let bytes = (0..<20_000).map { Byte(UInt8(truncatingIfNeeded: $0 &* 7)) }
                let reader = try Kernel.Thread.create {
                    var next = 0
                    var chunk = [UInt8](repeating: 0, count: 1000)
                    while next < 20_000 {
                        let count = unsafe read(ends.read, &chunk, chunk.count)
                        precondition(count > 0)
                        for unit in chunk.prefix(count) {
                            precondition(unit == UInt8(truncatingIfNeeded: next &* 7))
                            next += 1
                        }
                    }
                }
                #expect(try Terminal.Stream.stdin.write(bytes) == 20_000)
                try reader.join()
            }
        }

        @Test(.bug("https://github.com/rule-codes/Issues/issues/433"))
        func `a write that a signal interrupts goes on`() async {
            await #expect(processExitsWith: .success) {
                let ends = `Terminal.Stream.Failure Tests`.pipe()
                precondition(fcntl(ends.write, setPipeSize, 4096) == 4096)
                let full = [UInt8](repeating: 0, count: 4096)
                precondition(unsafe write(ends.write, full, 4096) == 4096)
                `Terminal.Stream.Failure Tests`.replaceInput(ends.write)
                var action = sigaction()
                unsafe action.__sigaction_handler.sa_handler = { _ in }
                precondition(unsafe sigaction(SIGUSR1, &action, nil) == 0)
                var unblocked = sigset_t()
                precondition(unsafe sigemptyset(&unblocked) == 0 && sigaddset(&unblocked, SIGUSR1) == 0)
                precondition(unsafe pthread_sigmask(SIG_UNBLOCK, &unblocked, nil) == 0)

                let writer = pthread_self()
                let other = try Kernel.Thread.create {
                    for _ in 0..<100 {
                        pthread_kill(writer, SIGUSR1)
                        usleep(1000)
                    }
                    var chunk = [UInt8](repeating: 0, count: 4096)
                    precondition(unsafe read(ends.read, &chunk, 4096) == 4096)
                }
                #expect(try Terminal.Stream.stdin.write([Byte(0x61)]) == 1)
                try other.join()
            }
        }

        @Test
        func `a stream that is not open, or open for its path alone, is not unblocked`() async {
            await #expect(processExitsWith: .success) {
                `Terminal.Stream.Failure Tests`.replaceInput(unsafe open("/", O_RDONLY | 0o10000000))
                #expect { try Terminal.Stream.stdin.write.unblock() } throws: {
                    ($0 as? Error::Error)?.code == .posix(EBADF) && "\($0)".contains("F_SETFL")
                }
                close(0)
                #expect { try Terminal.Stream.stdin.write.unblock() } throws: {
                    ($0 as? Error::Error)?.code == .posix(EBADF) && "\($0)".contains("F_GETFL")
                }
            }
        }

        @Test
        func `the size of a terminal is its rows and columns`() async {
            await #expect(processExitsWith: .success) {
                var primary: Int32 = -1
                var secondary: Int32 = -1
                var size = winsize(ws_row: 24, ws_col: 80, ws_xpixel: 0, ws_ypixel: 0)
                precondition(unsafe openpty(&primary, &secondary, nil, nil, &size) == 0)
                `Terminal.Stream.Failure Tests`.replaceInput(secondary)
                let found = try Terminal.Size.query(stream: .stdin)
                #expect(found == Terminal.Size(rows: 24, columns: 80))
                #expect(Terminal.Stream.stdin.interactive())
            }
        }
    }
#endif
