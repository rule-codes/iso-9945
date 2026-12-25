#if Socket
    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Socket.Message.Control {

        internal static var space: Int { 64 }

        internal func encode(into buffer: UnsafeMutableRawBufferPointer, used: Int) -> Int {
            var message = iso9945_control()
            switch self {
            case .trafficClass(let value, let family):
                message.kind = 1
                message.family = Int32(family)
                message.octet = UInt8(value)

            case .packet(.ipv4(let local, let interface)):
                message.kind = 2
                message.family = Int32(ISO.`9945`.Kernel.Socket.Address.Family.inet)
                message.iso9945_index = UInt32(interface)
                Swift::withUnsafeMutableBytes(of: &message.address) { bytes in
                    unsafe bytes.storeBytes(of: local.bigEndian, as: UInt32.self)
                }

            case .packet(.ipv6(let local, let interface)):
                message.kind = 2
                message.family = Int32(ISO.`9945`.Kernel.Socket.Address.Family.inet6)
                message.iso9945_index = UInt32(interface)
                message.address = local.octets
            }
            return unsafe iso9945_control_encode(buffer.baseAddress, buffer.count, used, &message)
        }

        internal static func decode(
            _ buffer: UnsafeRawBufferPointer,
            into messages: inout [Self]
        ) {
            var offset = 0
            var message = iso9945_control()
            while unsafe iso9945_control_decode(buffer.baseAddress, buffer.count, &offset, &message) == 1 {
                if let decoded = Self(message) {
                    messages.append(decoded)
                }
            }
        }

        private init?(_ message: iso9945_control) {
            let family = ISO.`9945`.Kernel.Socket.Address.Family(rawValue: message.family)
            let interface = ISO.`9945`.Kernel.Socket.Interface.Index(rawValue: message.iso9945_index)
            switch message.kind {
            case 1:
                self = .trafficClass(TrafficClass(rawValue: message.octet), family)

            case 2 where family == .inet6:
                self = .packet(.ipv6(local: ISO.`9945`.Kernel.Socket.Address.IPv6(address: message.address), interface: interface))

            case 2:
                let octets = Swift::withUnsafeBytes(of: message.address) { bytes in
                    unsafe bytes.loadUnaligned(as: UInt32.self)
                }
                self = .packet(.ipv4(local: IETF.RFC.`791`.IPv4.Address(bigEndian: octets), interface: interface))

            default:
                return nil
            }
        }
    }
#endif
