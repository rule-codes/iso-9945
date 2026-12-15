#if Socket
    public import ISO_9945
    public import Pair

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #elseif canImport(Android)
        internal import Android
    #else
        #error("ISO.9945.Kernel.Socket.Pair: unsupported platform (no Darwin, Glibc, Musl, or Android)")
    #endif

    extension ISO.`9945`.Kernel.Socket {

        public enum Pair: Sendable {}
    }

    extension ISO.`9945`.Kernel.Socket.Pair {

        public typealias Descriptors = Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor>

        public static func create() throws(ISO.`9945`.Kernel.Socket.Error) -> Descriptors {
            var fds: [Int32] = [0, 0]
            #if canImport(Darwin)
                let result = unsafe Darwin.socketpair(AF_UNIX, SOCK_STREAM, 0, &fds)
            #elseif canImport(Glibc)
                let result = unsafe Glibc.socketpair(AF_UNIX, Int32(SOCK_STREAM.rawValue), 0, &fds)
            #elseif canImport(Musl)
                let result = unsafe Musl.socketpair(AF_UNIX, SOCK_STREAM, 0, &fds)
            #elseif canImport(Android)
                let result = unsafe Android.socketpair(AF_UNIX, Int32(SOCK_STREAM.rawValue), 0, &fds)
            #else
                #error(
                    "ISO.9945.Kernel.Socket.Pair.create: unsupported platform (no Darwin, Glibc, Musl, or Android)"
                )
            #endif
            guard result == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }
            let first = ISO.`9945`.Kernel.Descriptor(_raw: fds[0])
            let second = ISO.`9945`.Kernel.Descriptor(_raw: fds[1])
            return Descriptors(
                try ISO.`9945`.Kernel.Socket.seal(first),
                try ISO.`9945`.Kernel.Socket.seal(second)
            )
        }
    }
#endif
