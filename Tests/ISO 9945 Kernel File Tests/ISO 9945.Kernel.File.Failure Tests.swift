#if File
    import Error
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    @_spi(Syscall) import Path
    import String
    import Testing

    @testable @_spi(Syscall) import ISO_9945_Kernel_File

    private typealias Kernel = ISO.`9945`.Kernel

    @Suite
    struct `ISO 9945.Kernel.File.Failure Tests` {
        @Test
        func `the last component of a relative path of one name is that name`() throws {
            let path: Path = "name"
            #expect(path.lastComponent?.string == "name")
        }

        @Test
        func `the components of a relative path are walked from both ends`() throws {
            let relative: Path = "first/last"
            let components = ISO.`9945`.Components(relative)
            #expect(components.map(\.string) == ["first", "last"])
            #expect(components.reversed().map(\.string) == ["last", "first"])
        }

        @Test
        func `reading and writing a closed descriptor is refused`() {
            var byte: UInt8 = 0
            withUnsafeMutableBytes(of: &byte) { buffer in
                let segments = unsafe [Kernel.IO.Vector.Segment(buffer)]
                #expect(throws: Kernel.IO.Read.Error.self) {
                    _ = try unsafe Kernel.IO.Vector.read(fd: -1, buffers: segments)
                }
                #expect(throws: Kernel.IO.Write.Error.self) {
                    _ = try unsafe Kernel.IO.Vector.write(fd: -1, buffers: segments)
                }
                #expect(throws: Kernel.IO.Read.Error.self) {
                    _ = try unsafe Kernel.IO.Read.pread(fd: -1, into: buffer, at: .zero)
                }
                #expect(throws: Kernel.IO.Write.Error.self) {
                    _ = try unsafe Kernel.IO.Write.pwrite(fd: -1, from: UnsafeRawBufferPointer(buffer), at: .zero)
                }
            }
        }

        @Test
        func `deleting relative to a closed descriptor is refused`() throws {
            var refused = false
            try Path.scope("iso-9945-missing") { path in
                do {
                    try unsafe path.withUnsafePointer { try unsafe Kernel.File.Delete.delete(fd: -1, path: $0) }
                } catch {
                    refused = true
                }
            }
            #expect(refused)
        }

        @Test
        func `a pipe error keeps a bad descriptor apart from other errors`() {
            errno = EBADF
            let handle = Kernel.Pipe.Error.current()
            errno = EIO
            let other = Kernel.Pipe.Error.current()
            guard case .handle = handle, case .platform = other else {
                Issue.record("\(handle), \(other)")
                return
            }
        }
    }
#endif
