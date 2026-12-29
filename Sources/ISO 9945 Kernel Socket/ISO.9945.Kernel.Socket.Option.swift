#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket {

        public enum Option {}
    }

    extension ISO.`9945`.Kernel.Socket.Option {

        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Int32 {
            try get(fd: descriptor._rawValue, level: level, name: Int32(name))
        }

        public static func set(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name,
            value: Int32
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try set(fd: descriptor._rawValue, level: level, name: Int32(name), value: value)
        }

        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Bool {
            try get(fd: descriptor._rawValue, level: level, name: Int32(name))
        }

        public static func set(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name,
            to setting: Setting
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try set(fd: descriptor._rawValue, level: level, name: Int32(name), enabled: setting == .enabled)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Option {

        internal static func get(
            fd: Int32,
            level: Level,
            name: Int32
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Int32 {
            var value: Int32 = 0
            try read(fd: fd, level: level, name: name, into: &value)
            return value
        }

        internal static func set(
            fd: Int32,
            level: Level,
            name: Int32,
            value: Int32
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try write(fd: fd, level: level, name: name, value: value)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Option {

        internal static func get(
            fd: Int32,
            level: Level,
            name: Int32
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Bool {
            let value: Int32 = try get(fd: fd, level: level, name: name)
            return value != 0
        }

        internal static func set(
            fd: Int32,
            level: Level,
            name: Int32,
            enabled: Bool
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try set(fd: fd, level: level, name: name, value: enabled ? 1 : 0)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Option {

        internal static func read<Value: BitwiseCopyable>(
            fd: Int32,
            level: Level,
            name: Int32,
            into value: inout Value
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            var length = socklen_t(clamping: MemoryLayout<Value>.size)
            let result = unsafe getsockopt(fd, Int32(level), name, &value, &length)
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
        }

        internal static func write<Value: BitwiseCopyable>(
            fd: Int32,
            level: Level,
            name: Int32,
            value: Value
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            var value = value
            let result = unsafe setsockopt(fd, Int32(level), name, &value, socklen_t(clamping: MemoryLayout<Value>.size))
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
        }
    }
#endif
