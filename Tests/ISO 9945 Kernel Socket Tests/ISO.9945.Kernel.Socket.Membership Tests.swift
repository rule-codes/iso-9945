#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Membership Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test
        func `an IPv4 group is joined once and left once`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
            let group = IETF.RFC.`791`.IPv4.Address(rawValue: 0xEF01_0203)
            let membership = try Socket.Membership.ipv4(group: group, interface: .named(loopback))
            try membership.join(socket)
            #expect(throws: Socket.Error.self) { try membership.join(socket) }
            try membership.leave(socket)
            #expect(throws: Socket.Error.self) { try membership.leave(socket) }
        }

        @Test(.enabled(if: Self.hasIPv6))
        func `an IPv6 group is joined once and left once`() throws {
            let socket = try Socket.Create.create(domain: .inet6, kind: .datagram)
            let group = Socket.Address.IPv6(segments: (0xFF15, 0, 0, 0, 0, 0, 0, 0x1234))
            let membership = try Socket.Membership.ipv6(group: group, interface: .named(loopback))
            try membership.join(socket)
            #expect(throws: Socket.Error.self) { try membership.join(socket) }
            try membership.leave(socket)
            #expect(throws: Socket.Error.self) { try membership.leave(socket) }
        }

        var loopback: Swift::String {
            #if canImport(Darwin)
                "lo0"
            #else
                "lo"
            #endif
        }

        static var hasIPv6: Bool {
            do throws(Socket.Error) {
                let socket = try Socket.Create.create(domain: .inet6, kind: .datagram)
                try Socket.Bind.bind(socket, address: ISO.`9945`.Kernel.Socket.Address.IPv6.loopback(port: 0))
                return true
            } catch {
                return false
            }
        }
    }
#endif
