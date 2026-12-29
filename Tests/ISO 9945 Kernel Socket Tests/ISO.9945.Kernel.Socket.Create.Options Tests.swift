#if Socket && File
    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Create.Options Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        static func isClosedOnExec(_ descriptor: borrowing ISO.`9945`.Kernel.Descriptor) -> Bool {
            fcntl(descriptor._rawValue, F_GETFD) & FD_CLOEXEC != 0
        }

        static func isNonBlocking(_ descriptor: borrowing ISO.`9945`.Kernel.Descriptor) -> Bool {
            fcntl(descriptor._rawValue, F_GETFL) & O_NONBLOCK != 0
        }

        @Test(arguments: [Socket.Options.none, .nonBlock, .closeOnExec, .asyncDefault])
        func `a socket has exactly the options it was made with`(_ options: Socket.Options) throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream, options: options)
            let isNonBlocking = Self.isNonBlocking(socket)
            #expect(isNonBlocking == options.contains(.nonBlock))
            let isClosedOnExec = Self.isClosedOnExec(socket)
            #expect(isClosedOnExec == options.contains(.closeOnExec))
        }

        @Test(arguments: [Socket.Options.none, .nonBlock, .closeOnExec, .asyncDefault])
        func `an accepted socket has exactly the stated options`(_ options: Socket.Options) throws {
            let listener = try Socket.Create.create(domain: .inet, kind: .stream)
            try Socket.Bind.bind(listener, address: Socket.Address.IPv4.loopback(port: 0))
            try Socket.Listen.listen(listener)
            let client = try Socket.Create.create(domain: .inet, kind: .stream)
            let local = try Socket.Name.local(listener)
            try Socket.Connect.connect(client, address: local.address, length: local.length)
            let accepted = try Socket.Accept.accept(listener, options: options)
            let isNonBlocking = Self.isNonBlocking(accepted)
            #expect(isNonBlocking == options.contains(.nonBlock))
            let isClosedOnExec = Self.isClosedOnExec(accepted)
            #expect(isClosedOnExec == options.contains(.closeOnExec))
        }

        @Test
        func `accepting without a waiting connection would block`() throws {
            let listener = try Socket.Create.create(domain: .inet, kind: .stream, options: .nonBlock)
            try Socket.Bind.bind(listener, address: Socket.Address.IPv4.loopback(port: 0))
            try Socket.Listen.listen(listener)
            #expect(throws: Socket.Error(code: .posix(EAGAIN))) {
                _ = try Socket.Accept.accept(listener, options: .none)
            }
        }

        @Test
        func `a datagram pair keeps the borders of its messages`() throws {
            let pair = try Socket.Pair.create(kind: .datagram, options: .nonBlock)
            let isNonBlocking = Self.isNonBlocking(pair.first)
            let isClosedOnExec = Self.isClosedOnExec(pair.second)
            #expect(isNonBlocking)
            #expect(!isClosedOnExec)
            _ = try Socket.Send.send(pair.first, from: [Byte(1), Byte(2)].span)
            _ = try Socket.Send.send(pair.first, from: [Byte(3)].span)
            var room: [Byte] = [Byte(0), Byte(0), Byte(0), Byte(0)]
            var span = room.mutableSpan
            let received = try Socket.Receive.receive(pair.second, into: &span)
            #expect(received == 2)
        }
    }
#endif
