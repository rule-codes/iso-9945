#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Accept Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket
        typealias Address = ISO.`9945`.Kernel.Socket.Address

        @Test
        func `an accepted connection names its client and carries its bytes`() throws {
            let listener = try Socket.Create.create(domain: .inet, kind: .stream)
            try Socket.Bind.bind(listener, address: Address.IPv4.loopback(port: 0))
            try Socket.Listen.listen(listener)
            let port = try #require(try Socket.Name.local(listener).address.ipv4?.port)
            let client = try Socket.Create.create(domain: .inet, kind: .stream)
            try Socket.Connect.connect(client, address: Address.IPv4.loopback(port: port))

            let accepted = try Socket.Accept.accept(listener)
            let address = accepted.address.ipv4
            #expect(try address == Socket.Name.local(client).address.ipv4)
            let length = accepted.length
            #expect(length == Address.IPv4.size)

            #expect(try Socket.Send.send(client, from: [Byte](utf8: "abc").span) == 3)
            var received = [Byte](utf8: "...")
            var span = received.mutableSpan
            #expect(try Socket.Receive.receive(accepted.descriptor, into: &span, options: .waitAll) == 3)
            #expect(received == [Byte](utf8: "abc"))
        }

        @Test
        func `an option that was enabled is disabled again`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            try Socket.Option.set(socket, level: .socket, name: .keepAlive, to: .enabled)
            try Socket.Option.set(socket, level: .socket, name: .keepAlive, to: .disabled)
            #expect(try !Socket.Option.get(socket, level: .socket, name: .keepAlive))
        }

        @Test
        func `a socket is bound to an address of any family`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(socket, address: Address.IPv4.loopback(port: 0).storage, length: Address.IPv4.size)
            #expect(try Socket.Name.local(socket).address.ipv4?.address == .loopback)
        }

        @Test(.enabled(if: Self.hasIPv6))
        func `an IPv6 socket is bound and connected by address`() throws {
            let receiver = try Socket.Create.create(domain: .inet6, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Address.IPv6.loopback(port: 0))
            let port = try #require(try Socket.Name.local(receiver).address.ipv6?.port)
            let sender = try Socket.Create.create(domain: .inet6, kind: .datagram)
            try Socket.Connect.connect(sender, address: Address.IPv6.loopback(port: port))
            #expect(try Socket.Name.peer(sender).address.ipv6?.port == port)
        }

        static var hasIPv6: Bool {
            do throws(Socket.Error) {
                let socket = try Socket.Create.create(domain: .inet6, kind: .datagram)
                try Socket.Bind.bind(socket, address: Address.IPv6.loopback(port: 0))
                return true
            } catch {
                return false
            }
        }
    }
#endif
