#if Socket
    public import ISO_9945
    public import Pair

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket {

        public enum Pair: Sendable {}
    }

    extension ISO.`9945`.Kernel.Socket.Pair {

        public typealias Descriptors = Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor>

        public static func create() throws(ISO.`9945`.Kernel.Socket.Error) -> Descriptors {
            var fds: (Int32, Int32) = (0, 0)
            let result = withUnsafeMutableBytes(of: &fds) { fds in
                unsafe socketpair(
                    Int32(ISO.`9945`.Kernel.Socket.Address.Family.unix),
                    Int32(ISO.`9945`.Kernel.Socket.Kind.stream),
                    0,
                    fds.baseAddress?.assumingMemoryBound(to: Int32.self)
                )
            }
            guard result == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }
            let first = ISO.`9945`.Kernel.Descriptor(_raw: fds.0)
            let second = ISO.`9945`.Kernel.Descriptor(_raw: fds.1)
            return Descriptors(
                try ISO.`9945`.Kernel.Socket.seal(first),
                try ISO.`9945`.Kernel.Socket.seal(second)
            )
        }
    }
#endif
