#if Socket
    public import ISO_9945
    public import Pair

    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Socket.Pair {

        public static func create(
            domain: ISO.`9945`.Kernel.Socket.Address.Family = .unix,
            kind: ISO.`9945`.Kernel.Socket.Kind,
            protocol: Int32 = 0,
            options: ISO.`9945`.Kernel.Socket.Options = .closeOnExec
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Descriptors {
            var first: Int32 = -1
            var second: Int32 = -1
            let result = unsafe iso9945_socketpair(
                Int32(domain),
                Int32(kind),
                `protocol`,
                options.contains(.nonBlock) ? 1 : 0,
                options.contains(.closeOnExec) ? 1 : 0,
                &first,
                &second
            )
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            return Descriptors(
                ISO.`9945`.Kernel.Descriptor(_raw: first),
                ISO.`9945`.Kernel.Descriptor(_raw: second)
            )
        }
    }
#endif
