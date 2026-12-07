#if Socket
    @_spi(Syscall) public import ISO_9945
    public import Standard_Library_Extensions_Span

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #elseif canImport(Android)
        internal import Android
    #else
        #error(
            "ISO.9945.Kernel.Socket.Receive: unsupported platform (no Darwin, Glibc, Musl, or Android)"
        )
    #endif

    extension ISO.`9945`.Kernel.Socket {

        public enum Receive {}
    }

    extension ISO.`9945`.Kernel.Socket.Receive {

        public static func receive(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into span: inout Span<Byte>.Mutable,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try receive(fd: descriptor._rawValue, into: &span, options: options)
        }

        public static func from(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into span: inout Span<Byte>.Mutable,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
            count: Cardinal, address: ISO.`9945`.Kernel.Socket.Address.Storage,
            addressLength: ISO.`9945`.Kernel.Socket.Address.Length
        ) {
            try from(fd: descriptor._rawValue, into: &span, options: options)
        }

        public static func message(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            header: inout ISO.`9945`.Kernel.Socket.Message.Header,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try message(fd: descriptor._rawValue, header: &header, options: options)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Receive {

        internal static func receive(
            fd: Int32,
            into span: inout Span<Byte>.Mutable,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal in

                var zero: UInt8 = 0
                let result = withUnsafeMutablePointer(to: &zero) { fallback in
                    unsafe platformReceive(
                        fd,
                        buffer.baseAddress ?? UnsafeMutableRawPointer(fallback),
                        buffer.count,
                        Int32(options)
                    )
                }
                return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.Socket.Error.current())
            }
        }

        internal static func from(
            fd: Int32,
            into span: inout Span<Byte>.Mutable,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
            count: Cardinal, address: ISO.`9945`.Kernel.Socket.Address.Storage,
            addressLength: ISO.`9945`.Kernel.Socket.Address.Length
        ) {
            try span.withUnsafeMutableBytes {
                (
                    buffer: UnsafeMutableRawBufferPointer
                ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
                    count: Cardinal, address: ISO.`9945`.Kernel.Socket.Address.Storage,
                    addressLength: ISO.`9945`.Kernel.Socket.Address.Length
                ) in

                var storage = ISO.`9945`.Kernel.Socket.Address.Storage()
                var addrLen = socklen_t(ISO.`9945`.Kernel.Socket.Address.Storage.size)

                var zero: UInt8 = 0
                let count = withUnsafeMutablePointer(to: &zero) { fallback in
                    unsafe storage.withUnsafeMutableBytes { ptr, _ in
                        let sockaddrPtr = unsafe ptr.assumingMemoryBound(to: sockaddr.self)
                        return unsafe recvfrom(
                            fd,
                            buffer.baseAddress ?? UnsafeMutableRawPointer(fallback),
                            buffer.count,
                            Int32(options),
                            sockaddrPtr,
                            &addrLen
                        )
                    }
                }

                guard count >= 0 else {
                    throw ISO.`9945`.Kernel.Socket.Error.current()
                }

                return (
                    count: Cardinal(UInt(count)), address: storage,
                    addressLength: ISO.`9945`.Kernel.Socket.Address.Length(UInt(addrLen))
                )
            }
        }

        internal static func message(
            fd: Int32,
            header: inout ISO.`9945`.Kernel.Socket.Message.Header,
            options: ISO.`9945`.Kernel.Socket.Message.Options = []
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
            let result = unsafe recvmsg(
                fd,
                &header.cValue,
                Int32(options)
            )

            return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.Socket.Error.current())
        }
    }

    private func platformReceive(
        _ fd: Int32,
        _ buf: UnsafeMutableRawPointer,
        _ len: Int,
        _ flags: Int32
    ) -> Int {
        #if canImport(Darwin)
            unsafe Darwin.recv(fd, buf, len, flags)
        #elseif canImport(Glibc)
            unsafe Glibc.recv(fd, buf, len, flags)
        #elseif canImport(Musl)
            unsafe Musl.recv(fd, buf, len, flags)
        #elseif canImport(Android)
            unsafe Android.recv(fd, buf, len, flags)
        #else
            #error(
                "ISO.9945.Kernel.Socket.Receive: unsupported platform (no Darwin, Glibc, Musl, or Android)"
            )
        #endif
    }
#endif
