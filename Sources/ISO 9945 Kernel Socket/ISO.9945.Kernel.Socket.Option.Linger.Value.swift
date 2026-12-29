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
            try read(fd: descriptor._rawValue, level: level, name: Int32(name), into: &value)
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
                let (whole, rest) = interval.attoseconds.quotientAndRemainder(dividingBy: 1_000_000_000_000_000_000)
                guard interval >= .zero, let seconds = Int32(exactly: rest > 0 ? whole &+ 1 : whole) else {
                    throw ISO.`9945`.Kernel.Socket.Error(code: .posix(EINVAL))
                }
                request.l_onoff = 1
                request.l_linger = seconds
            }
            try write(fd: descriptor._rawValue, level: level, name: Int32(name), value: request)
        }
    }
#endif
