#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Socket.Accept {

        public static func accept(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            options: ISO.`9945`.Kernel.Socket.Options
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.Descriptor {
            let fd = iso9945_accept(
                descriptor._rawValue,
                options.contains(.nonBlock) ? 1 : 0,
                options.contains(.closeOnExec) ? 1 : 0
            )
            guard fd >= 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            return ISO.`9945`.Kernel.Descriptor(_raw: fd)
        }
    }
#endif
