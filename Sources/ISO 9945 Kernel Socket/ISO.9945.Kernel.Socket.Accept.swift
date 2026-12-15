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

        public enum Accept {}
    }

    extension ISO.`9945`.Kernel.Socket.Accept {

        public static func accept(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Result {
            try accept(fd: descriptor._rawValue)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Accept {

        internal static func accept(fd: Int32) throws(ISO.`9945`.Kernel.Socket.Error) -> Result {
            var storage = ISO.`9945`.Kernel.Socket.Address.Storage()
            var addrLen = socklen_t(ISO.`9945`.Kernel.Socket.Address.Storage.size)

            let acceptedFd = unsafe storage.withUnsafeMutableBytes { ptr, _ in
                let sockaddrPtr = unsafe ptr.assumingMemoryBound(to: sockaddr.self)
                return unsafe platformAccept(fd, sockaddrPtr, &addrLen)
            }

            guard acceptedFd >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }

            return Result(
                descriptor: try ISO.`9945`.Kernel.Socket.seal(ISO.`9945`.Kernel.Descriptor(_raw: acceptedFd)),
                address: storage,
                length: ISO.`9945`.Kernel.Socket.Address.Length(UInt(addrLen))
            )
        }
    }

    private func platformAccept(
        _ fd: Int32,
        _ addr: UnsafeMutablePointer<sockaddr>,
        _ len: UnsafeMutablePointer<socklen_t>
    ) -> Int32 {
        #if canImport(Darwin)
            unsafe Darwin.accept(fd, addr, len)
        #elseif canImport(Glibc)
            unsafe Glibc.accept(fd, addr, len)
        #elseif canImport(Musl)
            unsafe Musl.accept(fd, addr, len)
        #endif
    }
#endif
