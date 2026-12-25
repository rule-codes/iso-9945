#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Option {

        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Linger {
            var value = linger()
            var length = socklen_t(MemoryLayout<linger>.size)
            let result = unsafe getsockopt(descriptor._rawValue, Int32(level), Int32(name), &value, &length)
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            guard value.l_onoff != 0 else { return .disabled }
            return .enabled(.seconds(Int64(value.l_linger)))
        }

        public static func set(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name,
            value: Linger
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            var request = linger()
            if case .enabled(let interval) = value {
                let (seconds, attoseconds) = interval.components
                guard interval >= .zero, let whole = Int32(exactly: seconds), whole < .max else {
                    throw ISO.`9945`.Kernel.Socket.Error(code: .posix(EINVAL))
                }
                request.l_onoff = 1
                request.l_linger = numericCast(attoseconds > 0 ? whole + 1 : whole)
            }
            let result = unsafe setsockopt(
                descriptor._rawValue,
                Int32(level),
                Int32(name),
                &request,
                socklen_t(MemoryLayout<linger>.size)
            )
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
        }
    }
#endif
