#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Message.Control Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        typealias Control = ISO.`9945`.Kernel.Socket.Message.Control
        typealias Address = ISO.`9945`.Kernel.Socket.Address

        @Test
        func `an IPv4 datagram carries its congestion mark and packet info`() throws {
            let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Address.IPv4.loopback(port: 0))
            try Socket.Option.set(receiver, level: .ip, name: .ipReceiveTypeOfService, to: .enabled)
            try Socket.Option.set(receiver, level: .ip, name: .ipPacketInformation, to: .enabled)
            let destination = try Socket.Name.local(receiver)

            let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
            let message = [Byte](utf8: "abc")
            let sent = try Socket.Send.to(
                sender,
                from: message.span,
                address: destination.address,
                addressLength: destination.length,
                control: [
                    .trafficClass(.init(congestion: .experienced), .inet),
                    .packet(.ipv4(local: .loopback)),
                ]
            )
            #expect(sent == 3)

            var control: [Control] = []
            var datagram: Socket.Receive.Datagram?
            let bytes = try [Byte](capacity: 8) { output in
                datagram = try Socket.Receive.datagram(receiver, into: &output, control: &control)
            }
            #expect(bytes == message)
            #expect(datagram?.isControlTruncated == false)
            #expect(Self.marks(in: control) == [.experienced])
            #expect(Self.destinations(in: control) == [.loopback])
        }

        @Test(.enabled(if: Self.hasIPv6))
        func `an IPv6 datagram carries its congestion mark and packet info`() throws {
            let receiver = try Socket.Create.create(domain: .inet6, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Address.IPv6.loopback(port: 0))
            try Socket.Option.set(receiver, level: .ipv6, name: .ipv6ReceiveTrafficClass, to: .enabled)
            try Socket.Option.set(receiver, level: .ipv6, name: .ipv6ReceivePacketInformation, to: .enabled)
            let destination = try Socket.Name.local(receiver)

            let sender = try Socket.Create.create(domain: .inet6, kind: .datagram)
            try Socket.Connect.connect(sender, address: destination.address, length: destination.length)
            let message = [Byte](utf8: "abc")
            let sent = try Socket.Send.send(
                sender,
                from: message.span,
                control: [
                    .trafficClass(.init(congestion: .capableZero), .inet6),
                    .packet(.ipv6(local: Address.IPv6.loopback(port: 0))),
                ]
            )
            #expect(sent == 3)

            var control: [Control] = []
            _ = try [Byte](capacity: 8) { output in
                _ = try Socket.Receive.datagram(receiver, into: &output, control: &control)
            }
            #expect(Self.marks(in: control) == [.capableZero])
            let local = control.compactMap { message -> UInt8? in
                guard case .packet(.ipv6(let address, _)) = message else { return nil }
                return address.octets.15
            }
            #expect(local == [1])
        }

        @Test
        func `a connected socket sends with control messages and reports a send without a peer`() throws {
            let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Address.IPv4.loopback(port: 0))
            try Socket.Option.set(receiver, level: .ip, name: .ipReceiveTypeOfService, to: .enabled)
            let destination = try Socket.Name.local(receiver)
            let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
            let message = [Byte](utf8: "abc")
            let marking: [Control] = [.trafficClass(.init(congestion: .experienced), .inet)]

            #expect(throws: Socket.Error.self) {
                try Socket.Send.send(sender, from: message.span, control: marking)
            }

            try Socket.Connect.connect(sender, address: destination.address, length: destination.length)
            let sent = try Socket.Send.send(sender, from: message.span, control: marking)
            #expect(sent == 3)

            var control: [Control] = []
            _ = try [Byte](capacity: 8) { output in
                _ = try Socket.Receive.datagram(receiver, into: &output, control: &control)
            }
            #expect(Self.marks(in: control) == [.experienced])
        }

        @Test
        func `control messages without room are dropped and Linux reports them truncated`() throws {
            let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Address.IPv4.loopback(port: 0))
            let destination = try Socket.Name.local(receiver)
            let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Option.set(receiver, level: .ip, name: .ipPacketInformation, to: .enabled)
            let message = [Byte](utf8: "a")
            _ = try Socket.Send.to(
                sender,
                from: message.span,
                address: destination.address,
                addressLength: destination.length
            )

            var datagram: Socket.Receive.Datagram?
            _ = try [Byte](capacity: 4) { output in
                datagram = try Socket.Receive.datagram(receiver, into: &output)
            }
            #if os(Linux)
                #expect(datagram?.isControlTruncated == true)
            #else
                #expect(datagram?.isControlTruncated == false)
            #endif
        }

        static func marks(in control: [Control]) -> [Control.Congestion] {
            control.compactMap { message in
                guard case .trafficClass(let value, _) = message else { return nil }
                return value.congestion
            }
        }

        static func destinations(in control: [Control]) -> [IETF.RFC.`791`.IPv4.Address] {
            control.compactMap { message in
                guard case .packet(.ipv4(let address, _)) = message else { return nil }
                return address
            }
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
