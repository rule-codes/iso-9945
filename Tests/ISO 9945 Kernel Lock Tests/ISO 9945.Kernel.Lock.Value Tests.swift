#if Lock && os(Linux)
    import Error
    @_spi(Syscall) import ISO_9945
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
    }
#endif
