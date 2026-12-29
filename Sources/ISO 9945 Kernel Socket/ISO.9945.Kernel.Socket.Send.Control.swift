#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Send {

        public static func send(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            from span: Swift::Span<Byte>,
            control: [ISO.`9945`.Kernel.Socket.Message.Control],
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try message(fd: descriptor._rawValue, from: span, to: nil, control: control, options: options)
        }

        public static func to(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            from span: Swift::Span<Byte>,
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            addressLength: ISO.`9945`.Kernel.Socket.Address.Length,
            control: [ISO.`9945`.Kernel.Socket.Message.Control],
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try message(
                fd: descriptor._rawValue,
                from: span,
                to: (address, addressLength),
                control: control,
                options: options
            )
        }

        private static func message(
            fd: Int32,
            from span: Swift::Span<Byte>,
            to destination: (address: ISO.`9945`.Kernel.Socket.Address.Storage, length: ISO.`9945`.Kernel.Socket.Address.Length)?,
            control: [ISO.`9945`.Kernel.Socket.Message.Control],
            options: ISO.`9945`.Kernel.Socket.Message.Options
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            var name = destination?.address ?? ISO.`9945`.Kernel.Socket.Address.Storage()
            let nameLength = destination.map { socklen_t(clamping: UInt($0.length)) } ?? 0
            return try withUnsafeTemporaryAllocation(
                byteCount: Swift::max(control.count, 1) * ISO.`9945`.Kernel.Socket.Message.Control.space,
                alignment: 8
            ) { (room: UnsafeMutableRawBufferPointer) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal in
                var used = 0
                for message in control {
                    used = unsafe message.encode(into: room, used: used)
                    guard used > 0 else { throw ISO.`9945`.Kernel.Socket.Error(code: .posix(EINVAL)) }
                }
                let result = span.withUnsafeBytes { buffer in
                    var vector = unsafe iovec(
                        iov_base: UnsafeMutableRawPointer(mutating: buffer.baseAddress),
                        iov_len: buffer.count
                    )
                    return unsafe name.withUnsafeMutableBytes { name, _ in
                        withUnsafeMutablePointer(to: &vector) { vector in
                            var header = unsafe msghdr()
                            if nameLength > 0 {
                                unsafe header.msg_name = name
                                unsafe header.msg_namelen = nameLength
                            }
                            unsafe header.msg_iov = vector
                            unsafe header.msg_iovlen = 1
                            if used > 0 {
                                unsafe header.msg_control = room.baseAddress
                                unsafe header.msg_controllen = .init(clamping: used)
                            }
                            return unsafe sendmsg(fd, &header, flags(options))
                        }
                    }
                }
                return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.Socket.Error.current())
            }
        }
    }
#endif
