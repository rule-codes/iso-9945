#if Socket
    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Socket.Option.Name {

        public static let ipReceiveTypeOfService = Self(rawValue: iso9945_ip_recvtos())

        public static let ipPacketInformation = Self(rawValue: iso9945_ip_pktinfo())

        public static let ipv6ReceiveTrafficClass = Self(rawValue: iso9945_ipv6_recvtclass())

        public static let ipv6ReceivePacketInformation = Self(rawValue: iso9945_ipv6_recvpktinfo())
    }
#endif
