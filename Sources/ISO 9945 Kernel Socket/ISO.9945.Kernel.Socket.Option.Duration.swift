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
            try read(fd: descriptor._rawValue, level: level, name: Int32(name), into: &value)
            return .seconds(Int64(value.tv_sec)) + .microseconds(Int64(value.tv_usec))
        }

        public static func set(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name,
            value: Duration
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            guard value >= .zero else { throw ISO.`9945`.Kernel.Socket.Error(code: .posix(EINVAL)) }
            let (whole, rest) = value.attoseconds.quotientAndRemainder(dividingBy: 1_000_000_000_000)
            let microseconds = rest > 0 ? whole &+ 1 : whole
            guard let seconds = time_t(exactly: microseconds / 1_000_000) else {
                // SOURCE: POSIX.1-2024, setsockopt, EDOM: a timeout too big for the timeout field.
                throw ISO.`9945`.Kernel.Socket.Error(code: .posix(EDOM))
            }
            var limit = timeval()
            limit.tv_sec = seconds
            limit.tv_usec = .init(truncatingIfNeeded: microseconds % 1_000_000)
            try write(fd: descriptor._rawValue, level: level, name: Int32(name), value: limit)
        }
    }
#endif
