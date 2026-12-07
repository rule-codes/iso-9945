#if Environment && File
    @_spi(Syscall) import Error
    import ISO_9945_Kernel_Test_Support
    @_spi(Syscall) import Path
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.IO.Write Tests` {}

    extension `ISO.9945.Kernel.IO.Write Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.IO.Write Tests`.Test.Unit {
        @Test
        func `write writes bytes to file`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "write-test")
            let fd = try KernelIOTest.open(at: path)
            defer { KernelIOTest.cleanup(path: path) }

            let content = Array("Hello, World!".utf8)
            let bytesWritten = try content.withUnsafeBytes { ptr in
                try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: ptr)
            }

            #expect(bytesWritten == 13)

            _ = try ISO.`9945`.Kernel.File.Seek.seek(fd, offset: 0, whence: .start)
            var buffer = [UInt8](repeating: 0, count: 13)
            _ = try buffer.withUnsafeMutableBytes { ptr in
                try unsafe ISO.`9945`.Kernel.IO.Read.read(fd, into: ptr)
            }
            #expect(Swift::String(decoding: buffer, as: UTF8.self) == "Hello, World!")
        }

        @Test
        func `write with empty buffer returns 0`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "write-test")
            let fd = try KernelIOTest.open(at: path)
            defer { KernelIOTest.cleanup(path: path) }

            let emptyBuffer = unsafe UnsafeRawBufferPointer(start: nil, count: 0)
            let bytesWritten = try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: emptyBuffer)

            #expect(bytesWritten == 0)
        }

        @Test
        func `write advances file position`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "write-test")
            let fd = try KernelIOTest.open(at: path)
            defer { KernelIOTest.cleanup(path: path) }

            let initialPos = try ISO.`9945`.Kernel.File.Seek.tell(fd)

            let content = Array("12345".utf8)
            _ = try content.withUnsafeBytes { ptr in
                try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: ptr)
            }

            let finalPos = try ISO.`9945`.Kernel.File.Seek.tell(fd)
            #expect(finalPos == initialPos + 5)
        }

        @Test
        func `multiple writes append correctly`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "write-test")
            let fd = try KernelIOTest.open(at: path)
            defer { KernelIOTest.cleanup(path: path) }

            let first = Array("First".utf8)
            let second = Array("Second".utf8)

            _ = try first.withUnsafeBytes { try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: $0) }
            _ = try second.withUnsafeBytes { try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: $0) }

            _ = try ISO.`9945`.Kernel.File.Seek.seek(fd, offset: 0, whence: .start)
            var buffer = [UInt8](repeating: 0, count: 11)
            _ = try buffer.withUnsafeMutableBytes { ptr in
                try unsafe ISO.`9945`.Kernel.IO.Read.read(fd, into: ptr)
            }
            #expect(Swift::String(decoding: buffer, as: UTF8.self) == "FirstSecond")
        }

        @Test
        func `pwrite writes at offset without changing position`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "write-test")
            let fd = try KernelIOTest.open(at: path)
            defer { KernelIOTest.cleanup(path: path) }

            let initial = Array("XXXXXXXXXX".utf8)
            _ = try initial.withUnsafeBytes { try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: $0) }

            let posAfterWrite = try ISO.`9945`.Kernel.File.Seek.tell(fd)

            let patch = Array("ABC".utf8)
            let bytesWritten = try patch.withUnsafeBytes { ptr in
                try unsafe ISO.`9945`.Kernel.IO.Write.pwrite(fd, from: ptr, at: ISO.`9945`.Kernel.File.Offset(3))
            }

            #expect(bytesWritten == 3)

            let posAfterPwrite = try ISO.`9945`.Kernel.File.Seek.tell(fd)
            #expect(posAfterPwrite == posAfterWrite)

            _ = try ISO.`9945`.Kernel.File.Seek.seek(fd, offset: 0, whence: .start)
            var buffer = [UInt8](repeating: 0, count: 10)
            _ = try buffer.withUnsafeMutableBytes { ptr in
                try unsafe ISO.`9945`.Kernel.IO.Read.read(fd, into: ptr)
            }
            #expect(Swift::String(decoding: buffer, as: UTF8.self) == "XXXABCXXXX")
        }

        @Test
        func `pwrite with empty buffer returns 0`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "write-test")
            let fd = try KernelIOTest.open(at: path)
            defer { KernelIOTest.cleanup(path: path) }

            let emptyBuffer = unsafe UnsafeRawBufferPointer(start: nil, count: 0)
            let bytesWritten = try unsafe ISO.`9945`.Kernel.IO.Write.pwrite(
                fd,
                from: emptyBuffer,
                at: ISO.`9945`.Kernel.File.Offset(0)
            )

            #expect(bytesWritten == 0)
        }

        @Test
        func `pwrite can extend file`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "write-test")
            let fd = try KernelIOTest.open(at: path)
            defer { KernelIOTest.cleanup(path: path) }

            let content = Array("End".utf8)
            let bytesWritten = try content.withUnsafeBytes { ptr in
                try unsafe ISO.`9945`.Kernel.IO.Write.pwrite(fd, from: ptr, at: ISO.`9945`.Kernel.File.Offset(10))
            }

            #expect(bytesWritten == 3)

            let size = try ISO.`9945`.Kernel.File.Seek.seek(fd, offset: 0, whence: .end)
            #expect(size == 13)
        }
    }

    extension `ISO.9945.Kernel.IO.Write Tests`.Test.`Edge Case` {
        @Test
        func `write throws on invalid descriptor`() {
            let content = Array("test".utf8)

            #expect(throws: ISO.`9945`.Kernel.IO.Write.Error.self) {
                try content.withUnsafeBytes { ptr in
                    try unsafe ISO.`9945`.Kernel.IO.Write.write(ISO.`9945`.Kernel.Descriptor(_raw: -1), from: ptr)
                }
            }
        }

        @Test
        func `pwrite throws on invalid descriptor`() {
            let content = Array("test".utf8)

            #expect(throws: ISO.`9945`.Kernel.IO.Write.Error.self) {
                try content.withUnsafeBytes { ptr in
                    try unsafe ISO.`9945`.Kernel.IO.Write.pwrite(
                        ISO.`9945`.Kernel.Descriptor(_raw: -1),
                        from: ptr,
                        at: ISO.`9945`.Kernel.File.Offset(0)
                    )
                }
            }
        }
    }
#endif
