#if File
    import Error
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.File.Seek Tests` {}

    extension `ISO.9945.Kernel.File.Seek Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    import ISO_9945_C_Library

    extension `ISO.9945.Kernel.File.Seek Tests`.Test.Unit {
        @Test
        func `POSIX.1-2024 lseek whence values are SEEK_SET, SEEK_CUR and SEEK_END`() {
            #expect(ISO.`9945`.Kernel.File.Seek.Whence.start.rawValue == SEEK_SET)
            #expect(ISO.`9945`.Kernel.File.Seek.Whence.current.rawValue == SEEK_CUR)
            #expect(ISO.`9945`.Kernel.File.Seek.Whence.end.rawValue == SEEK_END)
        }

        @Test
        func `each error states its number`() throws {
            typealias Seek = ISO.`9945`.Kernel.File.Seek
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            do throws(Seek.Error) {
                _ = try Seek.tell(pipe.read)
                Issue.record("a pipe has no position")
            } catch {
                #expect(error.code == .ESPIPE)
            }
            #expect(Seek.Error.invalidDescriptor.code == .EBADF)
            #expect(Seek.Error.invalidSeek.code == .EINVAL)
            #expect(Seek.Error.overflow.code == .EOVERFLOW)
            #expect(Seek.Error.platform(code: .EIO).code == .EIO)
        }
    }
#endif
