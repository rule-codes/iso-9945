#if File && Environment
    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Test_Support
    import Path
    import Testing
    import Time

    @Suite struct `ISO 9945.Kernel.File.Operations Tests` {
        typealias Kernel = ISO.`9945`.Kernel
        typealias File = ISO.`9945`.Kernel.File

        static func path<R>(_ text: Swift::String, _ body: (borrowing Path.Borrowed) throws -> R) throws -> R {
            var result: Result<R, any Swift::Error>?
            try Path.scope(text) { path in
                result = Result { try body(path) }
            }
            return try #require(result).get()
        }

        static func scratch(_ body: (Swift::String, borrowing Kernel.Descriptor) throws -> Void) throws {
            let name = KernelIOTest.Temporary.filePath(prefix: "operations")
            let descriptor = try KernelIOTest.open(at: name)
            defer { _ = unsafe unlink(name) }
            try body(name, descriptor)
        }

        static func owner() -> (Kernel.User.ID, Kernel.Group.ID) {
            (Kernel.User.ID(_unchecked: getuid()), Kernel.Group.ID(_unchecked: getgid()))
        }

        static func permissions(of name: Swift::String) throws -> UInt16 {
            try path(name) { try File.Stats.get(path: $0).permissions.rawValue }
        }

        @Test
        func `permissions are set by path and by descriptor`() throws {
            try Self.scratch { name, descriptor in
                try Self.path(name) { try File.Attributes.set(.init(rawValue: 0o600), at: $0) }
                #expect(try Self.permissions(of: name) == 0o600)
                try File.Attributes.set(.init(rawValue: 0o640), on: descriptor)
                #expect(try Self.permissions(of: name) == 0o640)
            }
            #expect(throws: File.Attributes.Error.self) {
                try Self.path("/nowhere/file") { try File.Attributes.set(.init(rawValue: 0o600), at: $0) }
            }
        }

        @Test
        func `ownership can be given to the current owner`() throws {
            let (user, group) = Self.owner()
            try Self.scratch { name, descriptor in
                try Self.path(name) { try File.Chown.chown(path: $0, uid: user, gid: group) }
                try Self.path(name) { try File.Chown.lchown(path: $0, uid: user, gid: group) }
                try File.Chown.fchown(descriptor, uid: user, gid: group)
                let stats = try Self.path(name) { try File.Stats.get(path: $0) }
                #expect(stats.uid == user)
                #expect(stats.gid == group)
            }
            #expect(throws: File.Chown.Error.self) {
                try Self.path("/nowhere/file") { try File.Chown.chown(path: $0, uid: user, gid: group) }
            }
        }

        @Test
        func `a descriptor switches between blocking and nonblocking`() throws {
            try Self.scratch { _, descriptor in
                try File.Control.setNonBlocking(descriptor)
                #expect(fcntl(descriptor._rawValue, F_GETFL) & O_NONBLOCK != 0)
                try File.Control.setBlocking(descriptor)
                #expect(fcntl(descriptor._rawValue, F_GETFL) & O_NONBLOCK == 0)
            }
            #expect(throws: File.Control.Error.self) {
                try File.Control.setNonBlocking(fd: -1)
            }
            #expect(throws: File.Control.Error.self) {
                try File.Control.setBlocking(fd: -1)
            }
        }

        @Test
        func `flush succeeds on a file and fails on a closed descriptor`() throws {
            try Self.scratch { _, descriptor in
                try File.Flush.fsync(descriptor)
                #if !canImport(Darwin)
                    try File.Flush.fdatasync(descriptor)
                #endif
            }
            #expect(throws: File.Flush.Error.self) { try File.Flush.fsync(fd: -1) }
            #if !canImport(Darwin)
                #expect(throws: File.Flush.Error.self) { try File.Flush.fdatasync(fd: -1) }
            #endif
        }

        @Test
        func `a file moves and is then deleted`() throws {
            try Self.scratch { name, _ in
                let moved = name + "-moved"
                try Self.path(name) { from in
                    try Self.path(moved) { try File.Move.move(from: from, to: $0) }
                }
                #expect(unsafe access(name, F_OK) != 0)
                try Self.path(moved) { try File.Delete.delete($0) }
                #expect(unsafe access(moved, F_OK) != 0)
                #expect(throws: File.Delete.Error.self) {
                    try Self.path(moved) { try File.Delete.delete($0) }
                }
                #expect(throws: File.Move.Error.self) {
                    try Self.path(moved) { from in
                        try Self.path(name) { try File.Move.move(from: from, to: $0) }
                    }
                }
            }
        }

        @Test
        func `a failed rename names its cause`() {
            #expect(File.Move.Error(code: .ENOENT) == .notFound)
            #expect(File.Move.Error(code: .EXDEV) == .crossDevice)
            #expect(File.Move.Error(code: .ENOTEMPTY) == .notEmpty)
        }

        @Test
        func `file times are set by path and by descriptor`() throws {
            try Self.scratch { name, descriptor in
                let first = Time::Time.Instant(secondsSinceUnixEpoch: 1_000)
                let second = Time::Time.Instant(secondsSinceUnixEpoch: 2_000)
                try Self.path(name) { try File.Times.set(access: first, modification: first, at: $0) }
                #expect(try Self.path(name) { try File.Stats.get(path: $0).modificationTime } == first)
                try File.Times.set(access: second, modification: second, on: descriptor)
                #expect(try Self.path(name) { try File.Stats.get(path: $0).modificationTime } == second)
            }
        }

        @Test
        func `a file truncates by path and by descriptor`() throws {
            try Self.scratch { name, descriptor in
                try File.Truncate.truncate(descriptor, to: .init(8))
                #expect(try Self.path(name) { try File.Stats.get(path: $0).size } == .init(8))
                try name.withCString { try unsafe File.Truncate.truncate(path: $0, to: .init(2)) }
                #expect(try Self.path(name) { try File.Stats.get(path: $0).size } == .init(2))
            }
        }

        @Test
        func `status follows a link unless asked not to`() throws {
            try Self.scratch { name, _ in
                let link = name + "-link"
                defer { _ = unsafe unlink(link) }
                try Self.path(name) { target in
                    try Self.path(link) { try Kernel.Link.Symbolic.create(target: target, at: $0) }
                }
                let followed = try Self.path(link) { try File.Stats.get(path: $0).type }
                let itself = try Self.path(link) { try File.Stats.lget(path: $0).type }
                #expect(followed == .regular)
                #expect(itself == .link(.symbolic))
                try Self.path(link) { _ = try Kernel.Link.Symbolic.readTarget(at: $0) }
                let length = try Self.path(link) {
                    try Kernel.Link.Symbolic.withTargetBytes(at: $0) { $0.count }
                }
                #expect(length == name.utf8.count)
            }
            #expect(throws: File.Stats.Error.self) {
                try Self.path("/nowhere/file") { try File.Stats.get(path: $0) }
            }
            #expect(throws: File.Stats.Error.self) {
                try Self.path("/nowhere/file") { try File.Stats.lget(path: $0) }
            }
            #expect(throws: Kernel.Link.Symbolic.Error.self) {
                try Self.path("/nowhere/file") { _ = try Kernel.Link.Symbolic.readTarget(at: $0) }
            }
            #expect(throws: Kernel.Link.Symbolic.Error.self) {
                try Self.path("/nowhere/file") { path in
                    try Self.path("/nowhere/link") { try Kernel.Link.Symbolic.create(target: path, at: $0) }
                }
            }
        }

        @Test
        func `a hard link names the same file`() throws {
            try Self.scratch { name, _ in
                let link = name + "-hard"
                defer { _ = unsafe unlink(link) }
                try Self.path(name) { existing in
                    try Self.path(link) { try Kernel.Link.create(at: $0, to: existing) }
                }
                let first = try Self.path(name) { try File.Stats.get(path: $0).inode }
                let second = try Self.path(link) { try File.Stats.get(path: $0).inode }
                #expect(first == second)
                #expect(throws: Kernel.Link.Error.self) {
                    try Self.path(name) { existing in
                        try Self.path(link) { try Kernel.Link.create(at: $0, to: existing) }
                    }
                }
            }
        }

        @Test
        func `a canonical path resolves a link`() throws {
            try Self.scratch { name, _ in
                let link = name + "-canonical"
                defer { _ = unsafe unlink(link) }
                _ = unsafe symlink(name, link)
                let count = try Self.path(link) { try Path.Canonical.withCanonicalBytes($0) { $0.count } }
                #expect(count >= name.utf8.count)
                try Self.path(link) { _ = try Path.Canonical.canonicalize($0) }
            }
            #expect(throws: Path.Canonical.Error.self) {
                try Self.path("/nowhere/file") { _ = try Path.Canonical.canonicalize($0) }
            }
        }

        @Test
        func `bytes written at an offset are read back`() throws {
            try Self.scratch { _, descriptor in
                let message = [Byte](utf8: "offset")
                let written = try Kernel.IO.Write.pwrite(descriptor, from: message.span, at: .init(0))
                #expect(written == 6)

                var bytes = [Byte](utf8: "......")
                var span = bytes.mutableSpan
                let read = try Kernel.IO.Read.pread(descriptor, into: &span, at: .init(0))
                #expect(read == 6)
                #expect(bytes == message)

                var sequential = [Byte](utf8: "......")
                var again = sequential.mutableSpan
                _ = try Kernel.IO.Read.read(descriptor, into: &again)
                #expect(sequential == message)
                let more = try Kernel.IO.Write.write(descriptor, from: message.span)
                #expect(more == 6)

                try File.Truncate.truncate(descriptor, to: .init(2))
                _ = try [Byte](capacity: 2) { output in
                    _ = try Kernel.IO.Read.read(descriptor, into: &output)
                }
            }
        }

        @Test
        func `a file handle reads and writes its file`() throws {
            let name = KernelIOTest.Temporary.filePath(prefix: "handle")
            defer { _ = unsafe unlink(name) }
            let handle = File.Handle(descriptor: try KernelIOTest.open(at: name))
            let message = [Byte](utf8: "handle")
            #expect(try handle.write(from: message.span) == 6)
            #expect(try handle.pwrite(from: message.span, at: .init(6)) == 6)

            var bytes = [Byte](utf8: "......")
            var span = bytes.mutableSpan
            #expect(try handle.pread(into: &span, at: .init(6)) == 6)
            #expect(bytes == message)
            var rest = bytes.mutableSpan
            _ = try handle.read(into: &rest)
        }

        @Test
        func `a filename is described by its text`() throws {
            let name = try ISO.`9945`.Filename("report.txt")
            #expect(Swift::String(name) == "report.txt")
            #expect(name.description == "report.txt")
            #expect(name.debugDescription.hasSuffix("(\"report.txt\")"))
            #expect(ISO.`9945`.Filename(unchecked: "report.txt") == name)

            var serialized: [Byte] = []
            ISO.`9945`.Filename.serialize(name, into: &serialized)
            #expect(serialized == [Byte](utf8: "report.txt"))
        }

        @Test
        func `device numbers combine a major and a minor`() {
            let device = Kernel.Device(major: 8, minor: 1)
            #expect(device.major == 8)
            #expect(device.minor == 1)
            #expect(device.description == "8:1")
        }

        @Test
        func `a file system reports the space available to its user`() throws {
            let stats = try Self.path("/tmp") { try File.System.Stats.get(path: $0) }
            #expect(try stats.available > 0)
        }

        @Test
        func `the stats of a file system hold its mount flags and claim no type`() throws {
            var expected = statvfs()
            try #require(unsafe statvfs("/", &expected) == 0)
            let stats = try Self.path("/") { try File.System.Stats.get(path: $0) }
            #expect(stats.type == nil)
            #expect(stats.options.contains(.readOnly) == (expected.f_flag & 1 != 0))
            #expect(stats.options.contains(.noSetUserID) == (expected.f_flag & 2 != 0))
        }

        @Test
        func `a duplicated descriptor refers to the same file`() throws {
            try Self.scratch { name, descriptor in
                let copy = try Kernel.Descriptor.Duplicate.duplicate(descriptor)
                let size = try File.Stats.get(descriptor: copy).size
                #expect(size == .init(0))
                var other = try KernelIOTest.open(at: name + "-other")
                defer { _ = unsafe unlink(name + "-other") }
                try Kernel.Descriptor.Duplicate.duplicate(descriptor, to: &other)
                #expect(try File.Stats.get(descriptor: other).inode == File.Stats.get(descriptor: descriptor).inode)
            }
            #expect(throws: Kernel.Descriptor.Duplicate.Error.self) {
                try Kernel.Descriptor.Duplicate.duplicate(fd: -1, toFd: -1)
            }
            #expect(!Kernel.Descriptor.Duplicate.Error.handle(.invalid).description.isEmpty)
        }
    }
#endif
