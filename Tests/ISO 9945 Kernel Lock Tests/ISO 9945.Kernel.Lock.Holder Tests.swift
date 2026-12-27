#if Lock && File && Environment && os(Linux)
    import Clock
    import Error
    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Lock
    import ISO_9945_Kernel_Process
    import ISO_9945_Kernel_Test_Support
    import Testing

    private typealias Lock = ISO.`9945`.Kernel.Lock

    @Suite
    struct `ISO 9945.Kernel.Lock.Holder Tests` {
        private static func descriptor(_ path: Swift::String) -> ISO.`9945`.Kernel.Descriptor {
            unsafe .init(_rawValue: open(path, O_RDWR | O_CREAT, 0o600))
        }

        private static func canAnotherProcess(_ kind: Int, _ path: Swift::String) throws -> Bool {
            try path.withCString { path in
                var record = flock()
                record.l_type = Int16(kind)
                switch try ISO.`9945`.Kernel.Process.Fork.fork() {
                case .child:
                    let result = unsafe fcntl(open(path, O_RDWR), F_SETLK, &record)
                    _exit(result == 0 ? 0 : 1)

                case .parent(let child):
                    var status: Int32 = -1
                    #expect(unsafe waitpid(Int32(child), &status, 0) == Int32(child))
                    return status == 0
                }
            }
        }

        private static func expectFree(_ path: Swift::String) throws {
            #expect(try canAnotherProcess(Int(F_WRLCK), path))
        }

        fileprivate static let ways: [Lock.Acquire] = [
            .try, .wait, .deadline(.init(offset: .seconds(1 << 40))),
        ]

        @Test(arguments: 0..<3)
        func `a token keeps other processes out until it is released`(way: Int) throws {
            let path = KernelIOTest.makeTempPath(prefix: "lock-holder")
            defer { KernelIOTest.cleanup(path: path) }
            var token = try Lock.Token(descriptor: Self.descriptor(path), kind: .exclusive, acquire: Self.ways[way])
            #expect(try !Self.canAnotherProcess(Int(F_RDLCK), path))
            try token.release()
            try Self.expectFree(path)
            try token.release()
        }

        @Test
        func `an exclusive scope keeps readers out, and only while it runs`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "lock-holder")
            defer { KernelIOTest.cleanup(path: path) }
            let isShut = try Lock.withExclusive(Self.descriptor(path)) { try !Self.canAnotherProcess(Int(F_RDLCK), path) }
            #expect(isShut)
            try Self.expectFree(path)
        }

        @Test
        func `a shared scope lets readers in and keeps writers out`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "lock-holder")
            defer { KernelIOTest.cleanup(path: path) }
            let (reads, writes) = try Lock.withShared(Self.descriptor(path)) {
                (try Self.canAnotherProcess(Int(F_RDLCK), path), try Self.canAnotherProcess(Int(F_WRLCK), path))
            }
            #expect(reads)
            #expect(!writes)
            try Self.expectFree(path)
        }

        @Test
        func `a waiting and an immediate lock hold until the unlock`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "lock-holder")
            defer { KernelIOTest.cleanup(path: path) }
            let descriptor = Self.descriptor(path)
            try Lock.lock(descriptor, range: .file, kind: .exclusive)
            #expect(try !Self.canAnotherProcess(Int(F_RDLCK), path))
            try Lock.unlock(descriptor, range: .file)
            try Self.expectFree(path)
            try Lock.Immediate.lock(descriptor, range: .file, kind: .shared)
            #expect(try !Self.canAnotherProcess(Int(F_WRLCK), path))
            #expect(try Self.canAnotherProcess(Int(F_RDLCK), path))
            try Lock.unlock(descriptor, range: .file)
            try Self.expectFree(path)
        }
    }
#endif
