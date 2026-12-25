#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Option.Duration Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test
        func `receive and send time limits read back`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            for name in [Socket.Option.Name.receiveTimeout, .sendTimeout] {
                let before: Duration = try Socket.Option.get(socket, level: .socket, name: name)
                #expect(before == .zero)
                try Socket.Option.set(socket, level: .socket, name: name, value: Duration.seconds(3))
                let after: Duration = try Socket.Option.get(socket, level: .socket, name: name)
                #expect(after == .seconds(3))
            }
        }

        @Test
        func `a time limit below a microsecond does not become no limit`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Option.set(socket, level: .socket, name: .receiveTimeout, value: Duration.nanoseconds(1))
            let limit: Duration = try Socket.Option.get(socket, level: .socket, name: .receiveTimeout)
            #expect(limit > .zero)

            try Socket.Bind.bind(socket, address: Socket.Address.IPv4.loopback(port: 0))
            var room = [Byte](utf8: "a")
            var span = room.mutableSpan
            #expect(throws: Socket.Error.self) {
                _ = try Socket.Receive.from(socket, into: &span)
            }
        }

        @Test
        func `a negative time limit is refused`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            #expect(throws: Socket.Error.self) {
                try Socket.Option.set(socket, level: .socket, name: .sendTimeout, value: Duration.seconds(-1))
            }
        }
    }
#endif
