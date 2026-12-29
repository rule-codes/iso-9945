#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Receive {

        public static func datagram(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into output: inout OutputSpan<Byte>,
            control: inout [ISO.`9945`.Kernel.Socket.Message.Control]
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Datagram {
            let fd = descriptor._rawValue
            return try withUnsafeTemporaryAllocation(byteCount: 256, alignment: 8) {
                (room: UnsafeMutableRawBufferPointer) throws(ISO.`9945`.Kernel.Socket.Error) -> Datagram in
                let received = try unsafe datagram(fd: fd, into: &output, room: room)
                unsafe ISO.`9945`.Kernel.Socket.Message.Control.decode(
                    UnsafeRawBufferPointer(rebasing: room.prefix(Int(clamping: received.used))),
                    into: &control
                )
                return received.datagram
            }
        }
    }
#endif
