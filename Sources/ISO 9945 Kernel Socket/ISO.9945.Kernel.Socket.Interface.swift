#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Socket {

        public struct Interface: Sendable {

            public let name: Swift::String

            public let index: Index

            public let isMulticast: Bool

            public internal(set) var assignments: [Assignment]
        }
    }

    extension ISO.`9945`.Kernel.Socket.Interface {

        public static func all() throws(ISO.`9945`.Kernel.Socket.Error) -> [Self] {
            var list: UnsafeMutableRawPointer? = nil
            guard unsafe iso9945_interfaces_open(&list) == 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            defer { unsafe iso9945_interfaces_close(list) }

            var interfaces: [Self] = []
            var positions: [Swift::String: Int] = [:]
            var cursor = UnsafeRawPointer(list)
            while true {
                var entry = unsafe iso9945_interface_entry()
                var address = ISO.`9945`.Kernel.Socket.Address.Storage()
                var netmask = ISO.`9945`.Kernel.Socket.Address.Storage()
                var peer = ISO.`9945`.Kernel.Socket.Address.Storage()
                let found = unsafe address.withUnsafeMutableBytes { address, _ in
                    unsafe netmask.withUnsafeMutableBytes { netmask, _ in
                        unsafe peer.withUnsafeMutableBytes { peer, _ in
                            unsafe iso9945_interfaces_next(&cursor, &entry, address, netmask, peer)
                        }
                    }
                }
                guard found == 1 else { return interfaces }
                let name = unsafe Swift::String(cString: entry.name)
                let position: Int
                if let known = positions[name] {
                    position = known
                } else {
                    position = interfaces.count
                    positions[name] = position
                    let index = try Index.named(name)
                    let isMulticast = unsafe entry.iso9945_multicast != 0
                    interfaces.append(Self(name: name, index: index, isMulticast: isMulticast, assignments: []))
                }
                guard unsafe entry.family != 0 else { continue }
                let masked = unsafe entry.iso9945_masked != 0
                let kind = unsafe entry.iso9945_peer
                interfaces[position].assignments.append(
                    Assignment(
                        address: address,
                        netmask: masked ? netmask : nil,
                        broadcast: kind == 1 ? peer : nil,
                        destination: kind == 2 ? peer : nil
                    )
                )
            }
        }
    }
#endif
