#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Socket {

        public enum Membership: Sendable {

            case ipv4(group: IETF.RFC.`791`.IPv4.Address, interface: Interface.Index = .any)

            case ipv6(group: ISO.`9945`.Kernel.Socket.Address.IPv6, interface: Interface.Index = .any)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Membership {

        public func join(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try change(fd: descriptor._rawValue, joining: 1)
        }

        public func leave(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try change(fd: descriptor._rawValue, joining: 0)
        }

        private func change(fd: Int32, joining: Int32) throws(ISO.`9945`.Kernel.Socket.Error) {
            let result =
                switch self {
                case .ipv4(let group, let interface):
                    Self.change(fd: fd, family: .inet, group: group.bigEndian, interface: interface, joining: joining)

                case .ipv6(let group, let interface):
                    Self.change(fd: fd, family: .inet6, group: group.octets, interface: interface, joining: joining)
                }
            guard result == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
        }

        private static func change<Group: BitwiseCopyable>(
            fd: Int32,
            family: ISO.`9945`.Kernel.Socket.Address.Family,
            group: Group,
            interface: ISO.`9945`.Kernel.Socket.Interface.Index,
            joining: Int32
        ) -> Int32 {
            withUnsafeBytes(of: group) { bytes in
                unsafe iso9945_membership(
                    fd,
                    Int32(family),
                    bytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                    UInt32(interface),
                    joining
                )
            }
        }
    }
#endif
