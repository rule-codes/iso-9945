#if Socket
    @_spi(Syscall) public import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.Socket {

        public enum Name {}
    }

    extension ISO.`9945`.Kernel.Socket.Name {

        public static func local(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            length: ISO.`9945`.Kernel.Socket.Address.Length
        ) {
            try local(fd: descriptor._rawValue)
        }

        public static func peer(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            length: ISO.`9945`.Kernel.Socket.Address.Length
        ) {
            try peer(fd: descriptor._rawValue)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Name {

        internal static func local(
            fd: Int32
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            length: ISO.`9945`.Kernel.Socket.Address.Length
        ) {
            var storage = ISO.`9945`.Kernel.Socket.Address.Storage()
            var addrLen = socklen_t(ISO.`9945`.Kernel.Socket.Address.Storage.size)

            let rc = unsafe storage.withUnsafeMutableBytes { ptr, _ in
                let sockaddrPtr = unsafe ptr.assumingMemoryBound(to: sockaddr.self)
                return unsafe getsockname(fd, sockaddrPtr, &addrLen)
            }

            guard rc == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }

            return (address: storage, length: ISO.`9945`.Kernel.Socket.Address.Length(UInt(addrLen)))
        }

        internal static func peer(
            fd: Int32
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
            address: ISO.`9945`.Kernel.Socket.Address.Storage,
            length: ISO.`9945`.Kernel.Socket.Address.Length
        ) {
            var storage = ISO.`9945`.Kernel.Socket.Address.Storage()
            var addrLen = socklen_t(ISO.`9945`.Kernel.Socket.Address.Storage.size)

            let rc = unsafe storage.withUnsafeMutableBytes { ptr, _ in
                let sockaddrPtr = unsafe ptr.assumingMemoryBound(to: sockaddr.self)
                return unsafe getpeername(fd, sockaddrPtr, &addrLen)
            }

            guard rc == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }

            return (address: storage, length: ISO.`9945`.Kernel.Socket.Address.Length(UInt(addrLen)))
        }
    }
#endif
