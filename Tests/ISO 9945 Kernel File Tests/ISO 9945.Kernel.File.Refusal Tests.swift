#if File && Environment
    import Either
    import Error
    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    @testable @_spi(Syscall) import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Test_Support
    import Path
    import String
    import Testing
    import Time

    private typealias Kernel = ISO.`9945`.Kernel
    private typealias File = ISO.`9945`.Kernel.File
    private typealias Fixture = `ISO 9945.Kernel.File.Operations Tests`

    @Suite
    struct `ISO 9945.Kernel.File.Refusal Tests` {
        @Test
        func `every call on a bad descriptor throws`() throws {
            let owner = Fixture.owner()
            let bad = Kernel.Descriptor.Validity.Error.invalid
            #expect(throws: Kernel.Descriptor.Duplicate.Error.handle(bad)) {
                _ = try Kernel.Descriptor.Duplicate.duplicate(fd: -1)
            }
            #expect(throws: Kernel.Descriptor.Duplicate.Error.handle(bad)) {
                _ = try Kernel.Descriptor.Duplicate.duplicate(
                    Kernel.Descriptor.Lent(Kernel.Descriptor(_rawValue: -1)),
                    minimum: 0
                )
            }
            #expect(throws: File.Attributes.Error.platform(Error::Error(code: .EBADF))) {
                try File.Attributes.set(.ownerReadWrite, fd: -1)
            }
            #expect(throws: File.Chown.Error.platform(Error::Error(code: .EBADF))) {
                try File.Chown.fchown(fd: -1, uid: owner.0, gid: owner.1)
            }
            #expect(throws: File.Chown.Error.platform(Error::Error(code: .EBADF))) {
                try File.Chown.fchown(Kernel.Descriptor(_rawValue: -1), uid: owner.0, gid: owner.1)
            }
            #expect(throws: File.Flush.Error.handle(bad)) { try File.Flush.fsync(Kernel.Descriptor(_rawValue: -1)) }
            #if !canImport(Darwin)
                #expect(throws: File.Flush.Error.handle(bad)) {
                    try File.Flush.fdatasync(Kernel.Descriptor(_rawValue: -1))
                }
            #endif
            #expect(throws: File.Stats.Error.handle(bad)) { _ = try File.Stats.get(fd: -1) }
            #expect(throws: Error::Error.self) { try File.Truncate.truncate(fd: -1, to: .init(1)) }
            var byte: UInt8 = 0
            withUnsafeMutableBytes(of: &byte) { buffer in
                #expect(throws: Kernel.IO.Read.Error.handle(bad)) {
                    try unsafe Kernel.IO.Read.pread(Kernel.Descriptor(_rawValue: -1), into: buffer, at: .zero)
                }
                #expect(throws: Kernel.IO.Write.Error.handle(bad)) {
                    try unsafe Kernel.IO.Write.pwrite(
                        Kernel.Descriptor(_rawValue: -1),
                        from: UnsafeRawBufferPointer(buffer),
                        at: .zero
                    )
                }
                let segments = unsafe [Kernel.IO.Vector.Segment(buffer)]
                segments.withUnsafeBufferPointer { segments in
                    #expect(throws: Kernel.IO.Read.Error.handle(bad)) {
                        try unsafe Kernel.IO.Vector.read(Kernel.Descriptor(_rawValue: -1), into: segments)
                    }
                    #expect(throws: Kernel.IO.Write.Error.handle(bad)) {
                        try unsafe Kernel.IO.Vector.write(Kernel.Descriptor(_rawValue: -1), from: segments)
                    }
                }
                #expect(throws: Kernel.IO.Read.Error.handle(bad)) {
                    try unsafe Kernel.IO.Vector.read(Kernel.Descriptor(_rawValue: -1), buffers: segments)
                }
                #expect(throws: Kernel.IO.Write.Error.handle(bad)) {
                    try unsafe Kernel.IO.Vector.write(Kernel.Descriptor(_rawValue: -1), buffers: segments)
                }
            }
        }

        @Test
        func `every call on a path that is not there throws`() throws {
            let owner = Fixture.owner()
            #expect(throws: File.Chown.Error.path(.notFound)) {
                try Fixture.path("/nowhere/file") { try File.Chown.lchown(path: $0, uid: owner.0, gid: owner.1) }
            }
            #expect(throws: File.System.Stats.Error.path(.notFound)) {
                _ = try Fixture.path("/nowhere/file") { try File.System.Stats.get(path: $0) }
            }
            #expect(throws: File.Times.Error.path(.notFound)) {
                try Fixture.path("/nowhere/file") {
                    try File.Times.set(
                        access: .init(secondsSinceUnixEpoch: 0),
                        modification: .init(secondsSinceUnixEpoch: 0),
                        at: $0
                    )
                }
            }
            #expect(throws: Error::Error.self) {
                try "/nowhere/file".withCString { try unsafe File.Truncate.truncate(path: $0, to: .init(1)) }
            }
            #expect(throws: Kernel.Link.Symbolic.Error.notFound) {
                _ = try Fixture.path("/nowhere/file") {
                    try Kernel.Link.Symbolic.withTargetBytes(at: $0) { $0.count }
                }
            }
            #expect(throws: Path.Canonical.Error.path(.notFound)) {
                _ = try Fixture.path("/nowhere/file") { try Path.Canonical.withCanonicalBytes($0) { $0.count } }
            }
            #expect(throws: File.Open.Error.path(.notFound)) {
                try Fixture.path("/nowhere/file") {
                    _ = try File.Open.open(path: $0, mode: .read, permissions: .ownerReadWrite, options: [])
                }
            }
            try Fixture.path("/nowhere/file") { path in
                unsafe path.withUnsafePointer { name in
                    #expect(throws: File.Move.Error.notFound) {
                        try unsafe File.Move.move(from: AT_FDCWD, oldPath: name, to: AT_FDCWD, newPath: name)
                    }
                    #expect(throws: Kernel.Link.Error.notFound) {
                        try unsafe Kernel.Link.create(
                            fromFd: AT_FDCWD,
                            existingPath: name,
                            atFd: AT_FDCWD,
                            linkPath: name
                        )
                    }
                    #expect(throws: Kernel.Link.Symbolic.Error.notFound) {
                        try unsafe Kernel.Link.Symbolic.create(target: name, relativeToFd: AT_FDCWD, linkPath: name)
                    }
                }
            }
        }

        @Test
        func `a mode opens a file for what it names`() throws {
            try Fixture.scratch { name, _ in
                func access(_ mode: File.Open.Mode) throws -> Int32 {
                    try Fixture.path(name) {
                        let file = try File.Open.open(path: $0, mode: mode, permissions: .ownerReadWrite, options: [])
                        return fcntl(file._rawValue, F_GETFL) & O_ACCMODE
                    }
                }
                let modes = try [access(.read), access(.write), access(.readWrite)]
                #expect(modes == [O_RDONLY, O_WRONLY, O_RDWR])
                #expect(throws: File.Open.Error.platform(Error::Error(code: .EINVAL))) {
                    try access(File.Open.Mode(read: false, write: false))
                }
            }
        }

        @Test
        func `a handle refuses what its descriptor was not opened for, and closes`() throws {
            try Fixture.scratch { (name: Swift::String, _: borrowing Kernel.Descriptor) throws in
                func handle(_ mode: File.Open.Mode) throws -> File.Handle {
                    File.Handle(
                        descriptor: try Path.scope(name) {
                            (path: borrowing Path.Borrowed) throws(File.Open.Error) -> Kernel.Descriptor in
                            try File.Open.open(path: path, mode: mode, permissions: .ownerReadWrite, options: [])
                        }
                    )
                }
                let writer = try handle(.write)
                let reader = try handle(.read)
                let refusal = Either<File.Handle.Error, Kernel.Interrupt>.left(.invalidHandle)
                var bytes = [Byte](utf8: "ab")
                #expect(throws: refusal) {
                    var span = bytes.mutableSpan
                    _ = try writer.read(into: &span)
                }
                #expect(throws: refusal) {
                    var span = bytes.mutableSpan
                    _ = try writer.pread(into: &span, at: .zero)
                }
                #expect(throws: refusal) { _ = try reader.write(from: bytes.span) }
                #expect(throws: refusal) { _ = try reader.pwrite(from: bytes.span, at: .zero) }
                var units: [UInt8] = [7, 8]
                try units.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) throws in
                    let source = UnsafeRawBufferPointer(buffer)
                    #expect(throws: refusal) { _ = try unsafe writer.read(into: buffer) }
                    #expect(throws: refusal) { _ = try unsafe writer.pread(into: buffer, at: .zero) }
                    #expect(throws: refusal) { _ = try unsafe reader.write(from: source) }
                    #expect(throws: refusal) { _ = try unsafe reader.pwrite(from: source, at: .zero) }
                    #expect(try unsafe writer.write(from: source) == 2)
                }
                units = [0, 0]
                #expect(try units.withUnsafeMutableBytes { try unsafe reader.read(into: $0) } == 2)
                #expect(units == [7, 8])
                try reader.close()
                try writer.close()
            }
        }

        @Test
        func `a buffer without memory reads and writes nothing`() throws {
            try Fixture.scratch { (_: Swift::String, descriptor: borrowing Kernel.Descriptor) throws in
                let empty = unsafe UnsafeMutableRawBufferPointer(start: nil, count: 0)
                let source = unsafe UnsafeRawBufferPointer(start: nil, count: 0)
                #expect(try unsafe Kernel.IO.Read.read(descriptor, into: empty) == 0)
                #expect(try unsafe Kernel.IO.Read.pread(descriptor, into: empty, at: .zero) == 0)
                #expect(try unsafe Kernel.IO.Write.write(descriptor, from: source) == 0)
                #expect(try unsafe Kernel.IO.Write.pwrite(descriptor, from: source, at: .zero) == 0)
            }
        }

        @Test
        func `a read fills an output after what it already holds`() throws {
            try Fixture.scratch { (_: Swift::String, descriptor: borrowing Kernel.Descriptor) throws in
                #expect(try Kernel.IO.Write.write(descriptor, from: [Byte](utf8: "cdef").span) == 4)
                #expect(try File.Seek.seek(descriptor, offset: 0, whence: .start) == 0)
                let bytes = try [Byte](capacity: 5) { (output: inout Span<Byte>.Output) throws in
                    output.append(Byte(bitPattern: 0x61))
                    output.append(Byte(bitPattern: 0x62))
                    #expect(try Kernel.IO.Read.read(descriptor, into: &output) == 3)
                }
                #expect(bytes == [Byte](utf8: "abcde"))
                #expect(try File.Seek.tell(descriptor) == 3)
                #expect(try File.Seek.seek(descriptor, offset: -1, whence: .end) == 3)
                #expect(try File.Seek.seek(descriptor, offset: 1, whence: .current) == 4)
            }
        }

        @Test
        func `sixteen segments are always taken, and more than the system's limit never`() throws {
            let limit = sysconf(Int32(truncatingIfNeeded: _SC_IOV_MAX))
            try Fixture.scratch { (_: Swift::String, descriptor: borrowing Kernel.Descriptor) throws in
                var bytes = [UInt8](repeating: 5, count: limit + 1)
                try bytes.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) throws in
                    let segments = unsafe buffer.indices.map {
                        unsafe Kernel.IO.Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: buffer[$0...$0]))
                    }
                    #expect(try unsafe Kernel.IO.Vector.write(descriptor, buffers: Array(segments.prefix(16))) == 16)
                    #expect(
                        try unsafe Kernel.IO.Vector.write(descriptor, buffers: Array(segments.dropLast()))
                            == Cardinal(UInt(limit))
                    )
                    let invalid = Error::Error(code: .EINVAL)
                    #expect(throws: Kernel.IO.Write.Error.platform(invalid)) {
                        try unsafe Kernel.IO.Vector.write(descriptor, buffers: segments)
                    }
                    #expect(throws: Kernel.IO.Read.Error.platform(invalid)) {
                        try unsafe Kernel.IO.Vector.read(descriptor, buffers: segments)
                    }
                    #expect(try File.Seek.seek(descriptor, offset: 0, whence: .start) == 0)
                    #expect(
                        try unsafe Kernel.IO.Vector.read(descriptor, buffers: Array(segments.dropLast()))
                            == Cardinal(UInt(limit))
                    )
                }
            }
        }

        @Test(arguments: [1, 255, 256, 257, 1000])
        func `the target of a symbolic link is read whole, whatever its length`(length: Int) throws {
            let link = KernelIOTest.Temporary.filePath(prefix: "target")
            defer { _ = unsafe unlink(link) }
            let target = Swift::String(repeating: "t", count: length)
            try Fixture.path(target) { target in
                try Fixture.path(link) { try Kernel.Link.Symbolic.create(target: target, at: $0) }
            }
            let count = try Fixture.path(link) { try Kernel.Link.Symbolic.withTarget(at: $0) { $0.count } }
            #expect(count == length)
            let same = try Fixture.path(link) {
                try Kernel.Link.Symbolic.withTargetBytes(at: $0) { bytes in
                    bytes.indices.allSatisfy { bytes[$0] == UInt8(ascii: "t") }
                }
            }
            #expect(same)
        }

        @Test
        func `the times of a link itself are set without those of its file`() throws {
            try Fixture.scratch { name, _ in
                let link = name + "-times"
                defer { _ = unsafe unlink(link) }
                try #require(unsafe symlink(name, link) == 0)
                let time = Time::Time.Instant(secondsSinceUnixEpoch: 77)
                let file = Time::Time.Instant(secondsSinceUnixEpoch: 55)
                let access = Time::Time.Instant(secondsSinceUnixEpoch: 33)
                try Fixture.path(link) { try File.Times.set(access: access, modification: file, at: $0) }
                try Fixture.path(link) {
                    try File.Times.set(access: time, modification: time, at: $0, symbolicLink: .unfollowed)
                }
                let itself = try Fixture.path(link) { try File.Stats.lget(path: $0) }
                let followed = try Fixture.path(link) { try File.Stats.get(path: $0) }
                #expect(itself.modificationTime == time)
                #expect(followed.modificationTime == file)
                #expect(followed.accessTime == access)
            }
        }

        @Test
        func `the write end of a pipe closes and leaves the read end at its end`() throws {
            let read = try Kernel.Pipe.Close.write(try Kernel.Pipe.pipe())
            var byte: UInt8 = 0
            let count = try withUnsafeMutableBytes(of: &byte) { try unsafe Kernel.IO.Read.read(read, into: $0) }
            #expect(count == 0)
        }

        @Test
        func `the read end of a pipe closes, which its write end is told`() throws {
            let write = try Kernel.Pipe.Close.read(try Kernel.Pipe.pipe())
            var state = pollfd(fd: write._rawValue, events: Int16(truncatingIfNeeded: POLLOUT), revents: 0)
            #expect(unsafe poll(&state, 1, 0) == 1)
            #expect(Int32(state.revents) & (Int32(POLLERR) | Int32(POLLHUP)) != 0)
        }

        @Test
        func `closing what is not open is refused`() throws {
            #expect(throws: Kernel.Close.Error.self) {
                try File.Handle(descriptor: Kernel.Descriptor(_rawValue: -1)).close()
            }
            #expect(throws: Kernel.Close.Error.self) {
                let pipe = Kernel.Pipe.Descriptors(
                    read: Kernel.Descriptor(_rawValue: -1),
                    write: Kernel.Descriptor(_rawValue: -1)
                )
                _ = try Kernel.Pipe.Close.write(pipe)
            }
            #expect(throws: Kernel.Close.Error.self) {
                let pipe = Kernel.Pipe.Descriptors(
                    read: Kernel.Descriptor(_rawValue: -1),
                    write: Kernel.Descriptor(_rawValue: -1)
                )
                _ = try Kernel.Pipe.Close.read(pipe)
            }
        }

        #if os(Linux)
            @Test
            func `a descriptor that only names a path takes no flags`() throws {
                let named = Kernel.Descriptor(_rawValue: unsafe open("/", 0o10_000_000))
                try #require(fcntl(named._rawValue, F_GETFL) >= 0)
                #expect(throws: File.Control.Error.handle(.invalid)) { try File.Control.setNonBlocking(named) }
                #expect(throws: File.Control.Error.handle(.invalid)) { try File.Control.setBlocking(named) }
            }
        #endif

        @Test
        func `a duplicate is another number for the same file`() throws {
            try Fixture.scratch { (_: Swift::String, descriptor: borrowing Kernel.Descriptor) throws in
                let copy = try Kernel.Descriptor.Duplicate.duplicate(descriptor)
                #expect(copy._rawValue != descriptor._rawValue)
                #expect(try File.Stats.get(descriptor: copy).inode == File.Stats.get(descriptor: descriptor).inode)
                let lent = try Kernel.Descriptor.Duplicate.duplicate(Kernel.Descriptor.Lent(descriptor), minimum: 64)
                #expect(lent._rawValue >= 64)
                #expect(fcntl(lent._rawValue, F_GETFD) & FD_CLOEXEC != 0)
            }
        }

        @Test
        func `a pipe is refused when no descriptor is left`() async {
            await #expect(processExitsWith: .success) {
                var limit = rlimit()
                #if canImport(Glibc)
                    let resource = __rlimit_resource_t(RLIMIT_NOFILE.rawValue)
                #else
                    let resource = RLIMIT_NOFILE
                #endif
                try #require(unsafe getrlimit(resource, &limit) == 0)
                let before = limit
                limit.rlim_cur = 0
                try #require(unsafe setrlimit(resource, &limit) == 0)
                var refusal: Kernel.Pipe.Error?
                do throws(Kernel.Pipe.Error) { _ = try Kernel.Pipe.pipe() } catch { refusal = error }
                limit = before
                try #require(unsafe setrlimit(resource, &limit) == 0)
                guard case .handle(.limit) = refusal else {
                    Issue.record("\(refusal as Any)")
                    return
                }
            }
        }
    }
#endif
