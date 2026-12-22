#if Terminal && os(Linux)
    import Error
    import Glibc
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) @testable import ISO_9945_Kernel_Terminal
    import ISO_9945_Kernel_Test_Support
    import Testing

    private typealias Termios = ISO.`9945`.Kernel.Termios
    private typealias TTY = ISO.`9945`.Kernel.TTY

    @Suite
    struct `ISO 9945.Kernel.Termios.Value Tests` {
        @Test
        func `attributes go through a pseudo-terminal and back`() throws {
            var primary: Int32 = -1
            var secondary: Int32 = -1
            try #require(unsafe openpty(&primary, &secondary, nil, nil, nil) == 0)
            defer { _ = close(primary) }
            let descriptor = ISO.`9945`.Kernel.Descriptor(_rawValue: secondary)

            let original = try Termios.Attributes.get(descriptor)
            let raw = original.withRaw()
            try Termios.Attributes.set(raw, on: descriptor)
            let applied = try Termios.Attributes.get(fd: secondary)
            let flags = unsafe applied.withUnsafeStorageBytes { buffer in
                unsafe buffer.loadUnaligned(as: termios.self).c_lflag
            }
            #expect(flags & tcflag_t(ICANON | ECHO) == 0)
            let answer = TTY.isTTY(descriptor)
            #expect(answer)
            #expect(TTY.isTTY(fd: secondary))
            let size = try TTY.Size.query(descriptor)
            #expect(size == TTY.Size(rows: size.rows, columns: size.columns))
        }

        @Test(.timeLimit(.minutes(1)))
        func `a pipe is not a terminal`() throws {
            var fds: [Int32] = [-1, -1]
            try #require(unsafe pipe(&fds) == 0)
            defer {
                _ = close(fds[0])
                _ = close(fds[1])
            }
            #expect(!TTY.isTTY(fd: fds[0]))
            #expect(throws: (any Swift.Error).self) { try TTY.Size.query(fd: fds[0]) }
            #expect(throws: (any Swift.Error).self) {
                try Termios.Attributes.set(Termios.Attributes(), fd: fds[0])
            }
        }

        @Test
        func `storage and actions keep their values`() {
            var attributes = Termios.Attributes(_storage: .init())
            attributes._rawStorage = attributes._rawStorage
            let count = unsafe attributes.withUnsafeMutableStorageBytes { $0.count }
            #expect(count >= MemoryLayout<termios>.size)
            #expect(Int32(Termios.Attributes.Action.now) == TCSANOW)
            #expect(Termios.Attributes.Action(_rawValue: 7).rawValue == 7)
        }

        @Test
        func `the standard streams answer whether they are terminals`() throws {
            let input = Terminal.Stream.stdin
            #expect(input.interactive() == (isatty(0) != 0))
            var answered = false
            do throws(Terminal.Error) {
                _ = try Terminal.Size.query(stream: .stdin)
                answered = true
            } catch {
                answered = false
            }
            #expect(answered == (isatty(0) != 0))
            let empty = unsafe UnsafeMutableRawBufferPointer(start: nil, count: 0)
            let read = try unsafe input.read(into: empty)
            #expect(read == 0)
        }
    }
#endif
