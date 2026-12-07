#if Socket
    @_spi(Syscall) public import ISO_9945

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
            "ISO.9945.Kernel.Socket.Connect: unsupported platform (no Darwin, Glibc, Musl, or Android)"
        )
    #endif

    extension ISO.`9945`.Kernel.Socket {

        public enum Connect {}
    }

    extension ISO.`9945`.Kernel.Socket.Connect {

        public static func connect(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            length: ISO.`9945`.Kernel.Socket.Address.Length
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try connect(fd: descriptor._rawValue, address: address, length: length)
        }

        public static func connect(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            address: ISO.`9945`.Kernel.Socket.Address.IPv4
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try connect(fd: descriptor._rawValue, address: address)
        }

        public static func connect(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            address: ISO.`9945`.Kernel.Socket.Address.IPv6
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try connect(fd: descriptor._rawValue, address: address)
        }

        public static func connect(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            address: ISO.`9945`.Kernel.Socket.Address.Unix
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try connect(fd: descriptor._rawValue, address: address)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Connect {

        internal static func connect(
            fd: Int32,
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            length: ISO.`9945`.Kernel.Socket.Address.Length
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            let rc = unsafe address.withUnsafeBytes { ptr, _ in
                let sockaddrPtr = unsafe ptr.assumingMemoryBound(to: sockaddr.self)
                return unsafe platformConnect(
                    fd,
                    sockaddrPtr,
                    socklen_t(length)
                )
            }

            guard rc == 0 else {
                if errno == EINTR {
                    throw ISO.`9945`.Kernel.Socket.Error.interrupted
                }
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }
        }

        internal static func connect(
            fd: Int32,
            address: ISO.`9945`.Kernel.Socket.Address.IPv4
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try connect(
                fd: fd,
                address: address.storage,
                length: ISO.`9945`.Kernel.Socket.Address.IPv4.size
            )
        }

        internal static func connect(
            fd: Int32,
            address: ISO.`9945`.Kernel.Socket.Address.IPv6
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try connect(
                fd: fd,
                address: address.storage,
                length: ISO.`9945`.Kernel.Socket.Address.IPv6.size
            )
        }

        internal static func connect(
            fd: Int32,
            address: ISO.`9945`.Kernel.Socket.Address.Unix
        ) throws(ISO.`9945`.Kernel.Socket.Error) {

            try connect(fd: fd, address: address.storage, length: address.length)
        }
    }

    private func platformConnect(
        _ fd: Int32,
        _ addr: UnsafePointer<sockaddr>,
        _ len: socklen_t
    ) -> Int32 {
        #if canImport(Darwin)
            unsafe Darwin.connect(fd, addr, len)
        #elseif canImport(Glibc)
            unsafe Glibc.connect(fd, addr, len)
        #elseif canImport(Musl)
            unsafe Musl.connect(fd, addr, len)
        #elseif canImport(Android)
            unsafe Android.connect(fd, addr, len)
        #else
            #error(
                "ISO.9945.Kernel.Socket.Connect: unsupported platform (no Darwin, Glibc, Musl, or Android)"
            )
        #endif
    }
#endif
