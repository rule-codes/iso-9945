#if Socket
    public import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.Socket {

        public enum Create {}
    }

    extension ISO.`9945`.Kernel.Socket.Create {

        public static func create(
            domain: ISO.`9945`.Kernel.Socket.Address.Family,
            kind: ISO.`9945`.Kernel.Socket.Kind,
            protocol: Int32 = 0
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.Descriptor {
            let fd = socket(Int32(domain), Int32(kind), `protocol`)

            guard fd >= 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }

            return try ISO.`9945`.Kernel.Socket.seal(ISO.`9945`.Kernel.Descriptor(_raw: fd))
        }
    }
#endif
