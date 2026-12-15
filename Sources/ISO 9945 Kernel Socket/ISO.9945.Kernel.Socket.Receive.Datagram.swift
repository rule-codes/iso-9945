#if Socket
    @_spi(Syscall) public import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.Socket.Receive {

        public struct Datagram: Sendable {

            public let address: ISO.`9945`.Kernel.Socket.Address.Storage

            public let length: ISO.`9945`.Kernel.Socket.Address.Length

            public let isTruncated: Bool
        }
    }

    extension ISO.`9945`.Kernel.Socket.Receive {

        public static func datagram(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into output: inout OutputSpan<Byte>
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Datagram {
            let fd = descriptor._rawValue
            return try unsafe output.withUnsafeMutableBufferPointer {
                (
                    buffer: UnsafeMutableBufferPointer<Byte>,
                    count: inout Int
                ) throws(ISO.`9945`.Kernel.Socket.Error) -> Datagram in
                let free = unsafe UnsafeMutableRawBufferPointer(UnsafeMutableBufferPointer(rebasing: buffer[count...]))
                var storage = ISO.`9945`.Kernel.Socket.Address.Storage()
                var vector = unsafe iovec(iov_base: free.baseAddress, iov_len: free.count)
                var header = unsafe msghdr()
                let received = unsafe storage.withUnsafeMutableBytes { name, length in
                    withUnsafeMutablePointer(to: &vector) { vector in
                        unsafe header.msg_name = name
                        unsafe header.msg_namelen = socklen_t(length)
                        unsafe header.msg_iov = vector
                        unsafe header.msg_iovlen = 1
                        return unsafe recvmsg(fd, &header, 0)
                    }
                }
                guard received >= 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
                count += received
                return unsafe Datagram(
                    address: storage,
                    length: ISO.`9945`.Kernel.Socket.Address.Length(UInt(header.msg_namelen)),
                    isTruncated: header.msg_flags & Int32(MSG_TRUNC) != 0
                )
            }
        }
    }
#endif
