#if Socket

    extension ISO.`9945`.Kernel.Socket.Message.Control {

        public enum Packet: Sendable {

            case ipv4(local: IETF.RFC.`791`.IPv4.Address, interface: ISO.`9945`.Kernel.Socket.Interface.Index = .any)

            case ipv6(local: ISO.`9945`.Kernel.Socket.Address.IPv6, interface: ISO.`9945`.Kernel.Socket.Interface.Index = .any)
        }
    }
#endif
