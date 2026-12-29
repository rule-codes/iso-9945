#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Option {

        @unsafe
        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            var length = socklen_t(clamping: buffer.count)
            let result = unsafe getsockopt(
                descriptor._rawValue,
                Int32(level),
                Int32(name),
                buffer.baseAddress,
                &length
            )
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            return Cardinal(UInt(length))
        }

        @unsafe
        public static func set(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            level: Level,
            name: Name,
            from buffer: UnsafeRawBufferPointer
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            let result = unsafe setsockopt(
                descriptor._rawValue,
                Int32(level),
                Int32(name),
                buffer.baseAddress,
                socklen_t(clamping: buffer.count)
            )
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
        }
    }
#endif
