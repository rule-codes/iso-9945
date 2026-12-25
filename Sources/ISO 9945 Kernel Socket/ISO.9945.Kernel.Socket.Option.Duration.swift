#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Option {

        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Duration {
            var value = timeval()
            var length = socklen_t(MemoryLayout<timeval>.size)
            let result = unsafe getsockopt(descriptor._rawValue, Int32(level), Int32(name), &value, &length)
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            return .seconds(Int64(value.tv_sec)) + .microseconds(Int64(value.tv_usec))
        }

        public static func set(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name,
            value: Duration
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            let (seconds, attoseconds) = value.components
            guard value >= .zero else { throw ISO.`9945`.Kernel.Socket.Error(code: .posix(EINVAL)) }
            var microseconds = (attoseconds + 999_999_999_999) / 1_000_000_000_000
            var whole = seconds
            if microseconds == 1_000_000 {
                whole += 1
                microseconds = 0
            }
            var limit = timeval()
            limit.tv_sec = numericCast(whole)
            limit.tv_usec = numericCast(microseconds)
            let result = unsafe setsockopt(
                descriptor._rawValue,
                Int32(level),
                Int32(name),
                &limit,
                socklen_t(MemoryLayout<timeval>.size)
            )
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
        }
    }
#endif
