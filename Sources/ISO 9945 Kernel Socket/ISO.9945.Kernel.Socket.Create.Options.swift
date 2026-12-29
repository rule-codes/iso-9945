#if Socket
    public import ISO_9945

    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Socket.Create {

        public static func create(
            domain: ISO.`9945`.Kernel.Socket.Address.Family,
            kind: ISO.`9945`.Kernel.Socket.Kind,
            protocol: Int32 = 0,
            options: ISO.`9945`.Kernel.Socket.Options
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.Descriptor {
            let fd = iso9945_socket(
                Int32(domain),
                Int32(kind),
                `protocol`,
                options.contains(.nonBlock) ? 1 : 0,
                options.contains(.closeOnExec) ? 1 : 0
            )
            guard fd >= 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            return ISO.`9945`.Kernel.Descriptor(_raw: fd)
        }
    }
#endif
