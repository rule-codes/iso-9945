#if Lock && os(Linux)
    import Error
    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    @_spi(Syscall) @testable import ISO_9945_Kernel_Lock
    import Memory
    import Tagged
    import Testing

    private typealias Lock = ISO.`9945`.Kernel.Lock

    @Suite
    struct `ISO 9945.Kernel.Lock.Value Tests` {
        @Test
        func `an error from a code names its cause`() {
            #expect(Lock.Error(Error::Error.Code.posix(35)) == .deadlock)
            #expect(Lock.Error(Error::Error.Code.posix(37)) == .unavailable)
            #expect(Lock.Error(Error::Error.Code.posix(4)) == .interrupted)
            #expect(Lock.Error(Error::Error.Code.posix(11)) == .contention)
            #expect(Lock.Error(Error::Error.Code.posix(5)) == .platform(code: .posix(5)))
        }

        @Test
        func `a range for a mapping covers it and a bad descriptor cannot be locked`() {
            let range = Lock.Range(
                forMappingAt: .init(0),
                length: .init(Int64(4096)),
                granularity: .init(_unchecked: Memory.Alignment.`4096`)
            )
            #expect(range != Lock.Range.file)
            #expect(throws: Lock.Error.self) {
                try Lock.Immediate.lock(fd: -1, range: Lock.Range.file, kind: .shared)
            }
        }

        @Test
        func `a range for a mapping that would round past the last offset ends there`() {
            let range = Lock.Range(
                forMappingAt: .init(0),
                length: .init(Int64.max - 1),
                granularity: .init(_unchecked: Memory.Alignment.`4096`)
            )
            #expect(range == .bytes(start: 0, end: .max))
        }

        @Test
        func `a range longer than a file can be is refused, for a lock and for an unlock`() {
            let range = Lock.Range.bytes(start: .init(Int64.min), end: .max)
            let refusal = Lock.Error.invalidRange(start: .min, end: .max)
            #expect(throws: refusal) { try Lock.lock(fd: -1, range: range, kind: .shared) }
            #expect(throws: refusal) { try Lock.unlock(fd: -1, range: range) }
            #expect(throws: refusal) { try Lock.Immediate.lock(fd: -1, range: range, kind: .exclusive) }
        }

        @Test
        func `a record states the kind and the bytes of its lock`() throws {
            let some = try #require(try Lock.record(Lock.Kind.shared.type, over: .bytes(start: 10, end: 30)))
            #expect(some.l_type == Int16(F_RDLCK))
            #expect(some.l_start == 10)
            #expect(some.l_len == 20)
            let whole = try #require(try Lock.record(Lock.Kind.exclusive.type, over: .file))
            #expect(whole.l_type == Int16(F_WRLCK))
            #expect(whole.l_start == 0)
            #expect(whole.l_len == 0)
            #expect(try Lock.record(Lock.Kind.shared.type, over: .bytes(start: 10, end: 10)) == nil)
        }

        @Test
        func `a range past the last offset ends there`() {
            #expect(Lock.Range.bytes(start: .max, length: .init(5 as Int64)) == .bytes(start: .max, end: .max))
            let mapped = Lock.Range(
                forMappingAt: .max,
                length: .init(5 as Int64),
                granularity: .init(_unchecked: Memory.Alignment.`4096`)
            )
            #expect(mapped == .bytes(start: .max, end: .max))
        }

        @Test
        func `a bad descriptor is refused by every way to lock and by unlock`() {
            let refusal = Lock.Error.platform(code: .posix(EBADF))
            #expect(throws: refusal) { try Lock.lock(fd: -1, range: .file, kind: .shared) }
            #expect(throws: refusal) { try Lock.unlock(fd: -1, range: .file) }
            #expect(throws: refusal) { try Lock.Immediate.lock(fd: -1, range: .file, kind: .shared) }
            #expect(throws: Never.self) { try Lock.lock(fd: -1, range: .bytes(start: 5, end: 5), kind: .shared) }
        }

        @Test
        func `a code of Windows keeps its code`() {
            #expect(Lock.Error(Error::Error.Code.win32(5)) == .platform(code: .win32(5)))
        }

        private static func null(_ mode: Int32) -> ISO.`9945`.Kernel.Descriptor {
            unsafe .init(_rawValue: open("/dev/null", mode))
        }

        @Test
        func `a descriptor that cannot take the lock is refused, with and without a deadline`() {
            let refusal = Lock.Scope.Error<Never>.lock(.platform(code: .posix(EBADF)))
            #expect { try Lock.withExclusive(Self.null(O_RDONLY)) {} } throws: { "\($0)" == "\(refusal)" }
            #expect { try Lock.withShared(Self.null(O_WRONLY)) {} } throws: { "\($0)" == "\(refusal)" }
            #expect {
                try Lock.withExclusive(Self.null(O_RDONLY), acquire: .deadline(.init(offset: .seconds(1 << 40)))) {}
            } throws: { "\($0)" == "\(refusal)" }
        }

        @Test
        func `an error of the body comes out of the scope`() {
            struct Failure: Swift::Error {}
            #expect { try Lock.withShared(Self.null(O_RDONLY)) { () throws(Failure) in throw Failure() } } throws: {
                if case Lock.Scope.Error<Failure>.body = $0 { true } else { false }
            }
        }
    }
#endif
