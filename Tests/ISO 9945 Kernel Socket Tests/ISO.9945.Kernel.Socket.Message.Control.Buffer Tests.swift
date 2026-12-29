#if Socket && File
    import ISO_9945_Kernel_File
    @testable import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Message.Control.Buffer Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket
        typealias Control = ISO.`9945`.Kernel.Socket.Message.Control
        typealias Address = ISO.`9945`.Kernel.Socket.Address

        @Test
        func `IPv6 control messages come back as they were written`() throws {
            let local = Address.IPv6(segments: (0xFD00, 1, 2, 3, 4, 5, 6, 7))
            let index = Socket.Interface.Index(rawValue: 7)
            let written: [Control] = [
                .trafficClass(.init(congestion: .capableOne), .inet6),
                .packet(.ipv6(local: local, interface: index)),
                .trafficClass(.init(rawValue: 0xFC), .inet6),
            ]
            var read: [Control] = []
            withUnsafeTemporaryAllocation(byteCount: written.count * Control.space, alignment: 8) { room in
                var used = 0
                for message in written {
                    used = unsafe message.encode(into: room, used: used)
                }
                unsafe Control.decode(UnsafeRawBufferPointer(rebasing: room[..<used]), into: &read)
            }

            try #require(read.count == 3)
            guard case .trafficClass(let first, .inet6) = read[0],
                case .packet(.ipv6(let address, let interface)) = read[1],
                case .trafficClass(let last, .inet6) = read[2]
            else {
                Issue.record("the messages came back as another kind")
                return
            }
            #expect(first.congestion == .capableOne)
            #expect(address.storage.ipv6?.segments.0 == 0xFD00)
            #expect(address.octets.15 == 7)
            #expect(interface == index)
            #expect(UInt8(last) == 0xFC)
        }

        @Test
        func `each congestion mark is read from the two low bits`() {
            for mark in [Control.Congestion.notCapable, .capableOne, .capableZero, .experienced] {
                #expect(Control.TrafficClass(congestion: mark).congestion == mark)
                #expect(Control.TrafficClass(rawValue: 0xB8 | mark.rawValue).congestion == mark)
            }
        }

        #if os(Linux)
            @Test
            func `an IPv4 datagram leaves from the address and interface of its packet info`() throws {
                let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
                try Socket.Bind.bind(receiver, address: Address.IPv4.loopback(port: 0))
                try Socket.Option.set(receiver, level: .ip, name: .ipPacketInformation, to: .enabled)
                let destination = try Socket.Name.local(receiver)
                let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
                let source = IETF.RFC.`791`.IPv4.Address(rawValue: 0x7F00_0002)
                let loopback = try Socket.Interface.Index.named("lo")
                _ = try Socket.Send.to(
                    sender,
                    from: [Byte](utf8: "a").span,
                    address: destination.address,
                    addressLength: destination.length,
                    control: [.packet(.ipv4(local: source, interface: loopback))]
                )

                var control: [Control] = []
                var datagram: Socket.Receive.Datagram?
                _ = try [Byte](capacity: 1) { output in
                    datagram = try Socket.Receive.datagram(receiver, into: &output, control: &control)
                }
                #expect(datagram?.address.ipv4?.address == source)
                #expect(datagram?.length == Address.IPv4.size)
                guard case .packet(.ipv4(_, let interface)) = try #require(control.first) else {
                    Issue.record("the packet info came back as another kind")
                    return
                }
                #expect(interface == loopback)
            }
        #endif
    }
#endif
