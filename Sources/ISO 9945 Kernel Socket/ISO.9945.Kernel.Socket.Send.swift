#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket {

        public enum Send {}
    }

    extension ISO.`9945`.Kernel.Socket.Send {

        public static func send(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            from span: Swift::Span<Byte>,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try send(fd: descriptor._rawValue, from: span, options: options)
        }

        public static func to(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            from span: Swift::Span<Byte>,
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            addressLength: ISO.`9945`.Kernel.Socket.Address.Length,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try to(
                fd: descriptor._rawValue,
                from: span,
                address: address,
                addressLength: addressLength,
                options: options
            )
        }

        public static func message(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            header: inout ISO.`9945`.Kernel.Socket.Message.Header,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try message(fd: descriptor._rawValue, header: &header, options: options)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Send {

        internal static func send(
            fd: Int32,
            from span: Swift::Span<Byte>,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try span.withUnsafeBytes { buffer throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal in

                var zero: UInt8 = 0
                let result = withUnsafePointer(to: &zero) { fallback in
                    unsafe platformSend(
                        fd,
                        buffer.baseAddress ?? UnsafeRawPointer(fallback),
                        buffer.count,
                        flags(options)
                    )
                }
                return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.Socket.Error.current())
            }
        }

        internal static func to(
            fd: Int32,
            from span: Swift::Span<Byte>,
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            addressLength: ISO.`9945`.Kernel.Socket.Address.Length,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try span.withUnsafeBytes { buffer throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal in

                var zero: UInt8 = 0
                let result = withUnsafePointer(to: &zero) { fallback in
                    unsafe address.withUnsafeBytes { ptr, _ in
                        let sockaddrPtr = unsafe ptr.assumingMemoryBound(to: sockaddr.self)
                        return unsafe sendto(
                            fd,
                            buffer.baseAddress ?? UnsafeRawPointer(fallback),
                            buffer.count,
                            flags(options),
                            sockaddrPtr,
                            socklen_t(clamping: UInt(addressLength))
                        )
                    }
                }
                return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.Socket.Error.current())
            }
        }

        internal static func message(
            fd: Int32,
            header: inout ISO.`9945`.Kernel.Socket.Message.Header,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            let result = unsafe sendmsg(
                fd,
                &header.cValue,
                flags(options)
            )

            return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.Socket.Error.current())
        }
    }

    extension ISO.`9945`.Kernel.Socket.Send {

        internal static func flags(_ options: ISO.`9945`.Kernel.Socket.Message.Options) -> Int32 {
            #if canImport(Darwin)
                Int32(options)
            #else
                Int32(options.union(.noSignal))
            #endif
        }
    }

    private func platformSend(
        _ fd: Int32,
        _ buf: UnsafeRawPointer,
        _ len: Int,
        _ flags: Int32
    ) -> Int {
        unsafe ISO_9945_C_Library.send(fd, buf, len, flags)
    }
#endif
