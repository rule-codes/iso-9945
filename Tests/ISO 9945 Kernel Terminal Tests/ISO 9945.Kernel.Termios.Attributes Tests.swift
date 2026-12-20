#if Terminal
    import Error
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) import ISO_9945_Kernel_File
    @_spi(Syscall) import ISO_9945_Kernel_Terminal
    import ISO_9945_Kernel_Test_Support
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    enum `ISO.9945.Kernel.Termios.Attributes Tests` {}

    extension `ISO.9945.Kernel.Termios.Attributes Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    #if canImport(Darwin)
        extension `ISO.9945.Kernel.Termios.Attributes Tests`.Test {
            struct Terminal: ~Copyable {
                let primary: Int32
                let secondary: Int32

                struct Unavailable: Swift.Error {}

                init() throws(Unavailable) {
                    let primary = posix_openpt(O_RDWR | O_NOCTTY)
                    guard primary >= 0 else { throw Unavailable() }
                    guard grantpt(primary) == 0, unlockpt(primary) == 0, let name = unsafe ptsname(primary) else {
                        close(primary)
                        throw Unavailable()
                    }
                    let secondary = unsafe open(name, O_RDWR | O_NOCTTY)
                    guard secondary >= 0 else {
                        close(primary)
                        throw Unavailable()
                    }
                    self.primary = primary
                    self.secondary = secondary
                }

                deinit {
                    close(secondary)
                    close(primary)
                }
            }

            static func localFlags(_ attributes: ISO.`9945`.Kernel.Termios.Attributes) -> tcflag_t {
                unsafe attributes.withUnsafeStorageBytes { buffer in
                    unsafe buffer.loadUnaligned(as: termios.self).c_lflag
                }
            }
        }

        extension `ISO.9945.Kernel.Termios.Attributes Tests`.Test.Unit {
            @Test
            func `POSIX.1-2024 tcgetattr reads the attributes of a pseudo-terminal`() throws {
                let terminal = try `ISO.9945.Kernel.Termios.Attributes Tests`.Test.Terminal()
                _ = try ISO.`9945`.Kernel.Termios.Attributes.get(fd: terminal.secondary)
            }

            @Test
            func `POSIX.1-2024 tcsetattr applies raw mode so ICANON and ECHO read back cleared`() throws {
                let terminal = try `ISO.9945.Kernel.Termios.Attributes Tests`.Test.Terminal()
                let original = try ISO.`9945`.Kernel.Termios.Attributes.get(fd: terminal.secondary)
                try ISO.`9945`.Kernel.Termios.Attributes.set(original.withRaw(), fd: terminal.secondary, action: .now)
                let applied = try ISO.`9945`.Kernel.Termios.Attributes.get(fd: terminal.secondary)
                let flags = `ISO.9945.Kernel.Termios.Attributes Tests`.Test.localFlags(applied)
                #expect(flags & tcflag_t(ICANON) == 0)
                #expect(flags & tcflag_t(ECHO) == 0)
            }

            @Test
            func `POSIX.1-2024 tcsetattr restores the original canonical and echo modes`() throws {
                let terminal = try `ISO.9945.Kernel.Termios.Attributes Tests`.Test.Terminal()
                let original = try ISO.`9945`.Kernel.Termios.Attributes.get(fd: terminal.secondary)
                try ISO.`9945`.Kernel.Termios.Attributes.set(original.withRaw(), fd: terminal.secondary)
                try ISO.`9945`.Kernel.Termios.Attributes.set(original, fd: terminal.secondary, action: .drain)
                let restored = try ISO.`9945`.Kernel.Termios.Attributes.get(fd: terminal.secondary)
                let expected = `ISO.9945.Kernel.Termios.Attributes Tests`.Test.localFlags(original)
                let mask = tcflag_t(ICANON | ECHO | ISIG | IEXTEN)
                let restoredFlags = `ISO.9945.Kernel.Termios.Attributes Tests`.Test.localFlags(restored)
                #expect(restoredFlags & mask == expected & mask)
            }
        }
    #endif

    extension `ISO.9945.Kernel.Termios.Attributes Tests`.Test.`Edge Case` {
        @Test(.timeLimit(.minutes(1)))
        func `POSIX.1-2024 tcgetattr on a pipe fails with ENOTTY`() throws {
            var fds: [Int32] = [-1, -1]
            try #require(unsafe pipe(&fds) == 0)
            defer {
                close(fds[0])
                close(fds[1])
            }
            do throws(Error::Error) {
                _ = try ISO.`9945`.Kernel.Termios.Attributes.get(fd: fds[0])
                Issue.record("tcgetattr on a pipe succeeded")
            } catch {
                #expect(error.code == .posix(ENOTTY))
            }
        }
    }
#endif
