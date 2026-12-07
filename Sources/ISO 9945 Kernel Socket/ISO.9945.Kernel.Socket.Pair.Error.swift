#if Socket
    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.Socket.Pair {

        public enum Error: Swift::Error, Sendable, Equatable {

            case platform(Platform)
        }

        static func currentError() -> ISO.`9945`.Kernel.Socket.Pair.Error {
            .platform(.posix(errno))
        }
    }

    extension ISO.`9945`.Kernel.Socket.Pair.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .platform(let p):
                switch p {
                case .posix(let code):
                    return "socketpair failed: errno \(code)"
                }
            }
        }
    }
#endif
