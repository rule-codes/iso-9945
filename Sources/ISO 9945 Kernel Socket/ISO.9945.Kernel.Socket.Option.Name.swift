#if Socket
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Option {

        public struct Name: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let error = Self(rawValue: SO_ERROR)

        public static let reuseAddress = Self(rawValue: SO_REUSEADDR)

        public static let keepAlive = Self(rawValue: SO_KEEPALIVE)

        public static let broadcast = Self(rawValue: SO_BROADCAST)

        #if canImport(Darwin)
            // SOURCE: POSIX.1-2024, sys/socket.h, SO_LINGER in seconds, which Darwin names SO_LINGER_SEC.
            public static let linger = Self(rawValue: SO_LINGER_SEC)
        #else
            public static let linger = Self(rawValue: SO_LINGER)
        #endif

        public static let receiveBuffer = Self(rawValue: SO_RCVBUF)

        public static let sendBuffer = Self(rawValue: SO_SNDBUF)

        public static let receiveTimeout = Self(rawValue: SO_RCVTIMEO)

        public static let sendTimeout = Self(rawValue: SO_SNDTIMEO)

        public static let outOfBandInline = Self(rawValue: SO_OOBINLINE)

        public static let type = Self(rawValue: SO_TYPE)
    }

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let tcpNoDelay = Self(rawValue: TCP_NODELAY)

        public static let tcpMaxSegmentSize = Self(rawValue: TCP_MAXSEG)
    }

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let ipTimeToLive = Self(rawValue: IP_TTL)

        public static let ipTypeOfService = Self(rawValue: IP_TOS)
    }

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let ipv6UnicastHops = Self(rawValue: IPV6_UNICAST_HOPS)

        public static let ipv6Only = Self(rawValue: IPV6_V6ONLY)
    }

    extension Int32 {

        @inlinable
        public init(_ name: ISO.`9945`.Kernel.Socket.Option.Name) {
            self = name.rawValue
        }
    }
#endif
