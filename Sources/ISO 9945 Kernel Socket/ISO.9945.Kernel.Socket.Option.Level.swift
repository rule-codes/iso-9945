#if Socket
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Option {

        public struct Level: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Option.Level {

        public static let socket = Self(rawValue: SOL_SOCKET)

        public static let tcp = Self(rawValue: Int32(truncatingIfNeeded: IPPROTO_TCP))

        public static let ip = Self(rawValue: Int32(truncatingIfNeeded: IPPROTO_IP))

        public static let ipv6 = Self(rawValue: Int32(truncatingIfNeeded: IPPROTO_IPV6))
    }

    extension Int32 {

        @inlinable
        public init(_ level: ISO.`9945`.Kernel.Socket.Option.Level) {
            self = level.rawValue
        }
    }
#endif
