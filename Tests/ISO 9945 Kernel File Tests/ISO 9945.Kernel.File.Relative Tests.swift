#if File && Environment
    import Error
    #if canImport(Darwin)
        import Darwin
    #else
        import Glibc
    #endif
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Test_Support
    import Path
    import String
    import Tagged
    import Testing
    import Time

    private typealias Kernel = ISO.`9945`.Kernel
    private typealias File = ISO.`9945`.Kernel.File

    private func withPath<R>(_ text: Swift::String, _ body: (borrowing Path.Borrowed) throws -> R) throws -> R {
        var result: Result<R, any Swift::Error>?
        try Path.scope(text) { path in
            result = Result { try body(path) }
        }
        return try #require(result).get()
    }

    private func pointer<R>(_ text: Swift::String, _ body: (UnsafePointer<Path.Char>) throws -> R) throws -> R {
        try withPath(text) { path in
            try unsafe path.withUnsafePointer { try unsafe body($0) }
        }
    }

    private func current() -> Kernel.Descriptor {
        Kernel.Descriptor(_rawValue: unsafe open(".", O_RDONLY))
    }

    @Suite
    struct `ISO 9945.Kernel.File.Relative Tests` {
        @Test
        func `a file is linked, moved and deleted by every form of address`() throws {
            let name = KernelIOTest.Temporary.filePath(prefix: "relative")
            let created = try KernelIOTest.open(at: name)
            _ = consume created
            let linked = name + "-hard"
            let moved = name + "-moved"
            let symbolic = name + "-symbolic"
            defer {
                for path in [name, linked, moved, symbolic] { _ = unsafe unlink(path) }
            }
            let directory = current()
            let other = current()

            try unsafe pointer(linked) { link in
                try unsafe pointer(name) { existing in
                    try unsafe Kernel.Link.create(
                        fromFd: AT_FDCWD,
                        existingPath: existing,
                        atFd: AT_FDCWD,
                        linkPath: link
                    )
                }
            }
            #expect(try withPath(linked) { try File.Stats.get(path: $0).linkCount.underlying } == 2)

            try unsafe pointer(linked) { old in
                try unsafe pointer(moved) { new in
                    try unsafe File.Move.move(from: directory, oldPath: old, to: other, newPath: new)
                }
            }
            try unsafe pointer(moved) { old in
                try unsafe pointer(linked) { new in
                    try unsafe File.Move.move(from: AT_FDCWD, oldPath: old, to: AT_FDCWD, newPath: new)
                }
            }
            try withPath(linked) { old in
                try withPath(moved) { new in
                    try File.Move.move(from: old, to: new)
                }
            }

            try unsafe pointer(name) { target in
                try unsafe pointer(symbolic) { link in
                    try unsafe Kernel.Link.Symbolic.create(
                        target: target,
                        relativeToFd: AT_FDCWD,
                        linkPath: link
                    )
                }
            }
            let followed = try unsafe pointer(symbolic) { try unsafe File.Stats.get(at: $0).type }
            let unfollowed = try unsafe pointer(symbolic) { try unsafe File.Stats.lget(at: $0).type }
            #expect(followed != unfollowed)

            try unsafe pointer(moved) { try unsafe File.Delete.delete(fd: AT_FDCWD, path: $0) }
            try withPath(symbolic) { try File.Delete.delete($0) }
            #expect(throws: (any Swift::Error).self) {
                try withPath(moved) { try File.Delete.delete($0) }
            }
        }

        @Test
        func `vectored writes and reads gather and scatter the bytes`() throws {
            let pipe = try Kernel.Pipe.pipe()
            var source: [UInt8] = [1, 2, 3, 4]
            var target: [UInt8] = [0, 0, 0, 0]
            let written = try source.withUnsafeMutableBytes { buffer in
                let segment = unsafe Kernel.IO.Vector.Segment(buffer)
                return try unsafe Kernel.IO.Vector.write(pipe.write, buffers: [segment])
            }
            #expect(Int(bitPattern: written) == 4)
            let read = try target.withUnsafeMutableBytes { buffer in
                let segment = unsafe Kernel.IO.Vector.Segment(UnsafeRawBufferPointer(buffer))
                return try unsafe Kernel.IO.Vector.read(pipe.read, buffers: [segment])
            }
            #expect(Int(bitPattern: read) == 4)
            #expect(target == source)
            #expect(throws: (any Swift::Error).self) {
                try unsafe Kernel.IO.Vector.read(pipe.read, buffers: [])
            }
            #expect(throws: (any Swift::Error).self) {
                try unsafe Kernel.IO.Vector.write(pipe.write, buffers: [])
            }
            let empty = unsafe Kernel.IO.Vector.Segment(base: nil, length: 0)
            #expect(unsafe empty.base == nil)
        }

        @Test
        func `a handle reads and writes at an offset`() throws {
            let name = KernelIOTest.Temporary.filePath(prefix: "handle-offset")
            defer { _ = unsafe unlink(name) }
            let handle = File.Handle(descriptor: try KernelIOTest.open(at: name))
            var source: [UInt8] = [7, 8]
            var target: [UInt8] = [0]
            let written = try source.withUnsafeMutableBytes { buffer in
                try unsafe handle.pwrite(from: UnsafeRawBufferPointer(buffer), at: .init(0))
            }
            #expect(Int(bitPattern: written) == 2)
            let read = try target.withUnsafeMutableBytes { buffer in
                try unsafe handle.pread(into: buffer, at: .init(1))
            }
            #expect(Int(bitPattern: read) == 1)
            #expect(target == [8])
        }

        @Test
        func `a handle error keeps what failed`() {
            let operation = File.Handle.Operation.read
            let invalid = File.Handle.Error(from: Kernel.IO.Read.Error.handle(.invalid), operation: operation)
            #expect(invalid == .invalidHandle)
            #expect(
                File.Handle.Error(from: Kernel.IO.Write.Error.handle(.invalid), operation: .write) == .invalidHandle
            )
            #expect(
                File.Handle.Error(from: Kernel.IO.Read.Error.platform(.init(code: .EIO)), operation: operation)
                    == .platform(code: .EIO, operation: operation)
            )
            #expect(
                File.Handle.Error(from: Kernel.IO.Write.Error.platform(.init(code: .EIO)), operation: .write)
                    == .platform(code: .EIO, operation: .write)
            )
        }

        @Test
        func `failed reads, writes and seeks name the bad handle`() {
            var byte: UInt8 = 0
            withUnsafeMutableBytes(of: &byte) { buffer in
                #expect(throws: Kernel.IO.Read.Error.self) {
                    try unsafe Kernel.IO.Read.read(Kernel.Descriptor(_rawValue: -1), into: buffer)
                }
                #expect(throws: Kernel.IO.Write.Error.self) {
                    try unsafe Kernel.IO.Write.write(Kernel.Descriptor(_rawValue: -1), from: UnsafeRawBufferPointer(buffer))
                }
            }
            #expect(throws: File.Seek.Error.self) {
                try File.Seek.tell(fd: -1)
            }
            #expect(throws: File.Times.Error.self) {
                try File.Times.set(access: .init(secondsSinceUnixEpoch: 0), modification: .init(secondsSinceUnixEpoch: 0), fd: -1)
            }
        }

        @Test
        func `option values and the read end of a pipe`() throws {
            #expect(File.Advice(rawValue: 1).rawValue == 1)
            #expect(File.At.Options(rawValue: 0).isEmpty)
            let pipe = try Kernel.Pipe.pipe()
            _ = try Kernel.Pipe.Close.read(pipe)
            let other = try Kernel.Pipe.pipe()
            var byte: UInt8 = 0
            withUnsafeMutableBytes(of: &byte) { buffer in
                #expect(throws: Kernel.IO.Read.Error.self) {
                    try unsafe Kernel.IO.Read.read(other.write, into: buffer)
                }
                #expect(throws: Kernel.IO.Write.Error.self) {
                    try unsafe Kernel.IO.Write.write(other.read, from: UnsafeRawBufferPointer(buffer))
                }
            }
        }
    }
#endif
