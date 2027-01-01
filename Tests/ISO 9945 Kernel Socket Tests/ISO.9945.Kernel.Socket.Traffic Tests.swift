#if Socket && File
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Standard_Library_Extensions_Test_Support
    import Testing

    import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket {
        @Suite(.hang) struct Traffic {
            typealias Socket = ISO.`9945`.Kernel.Socket
            typealias Address = ISO.`9945`.Kernel.Socket.Address

            struct Endpoint: ~Copyable {
                let socket: ISO.`9945`.Kernel.Descriptor
                let address: Address.Storage
                let length: Address.Length
            }

            static func bound() throws -> Endpoint {
                let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
                try Socket.Bind.bind(socket, address: Address.IPv4.loopback(port: 0))
                let local = try Socket.Name.local(socket)
                return Endpoint(socket: socket, address: local.address, length: local.length)
            }

            static func buffer(_ count: Int) -> [Byte] {
                [Byte](utf8: Swift::String(repeating: ".", count: count))
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Traffic {
        @Test
        func `a datagram arrives with the address of its sender`() throws {
            let receiver = try Self.bound()
            let sender = try Self.bound()
            let message: [Byte] = [Byte](utf8: "abc")

            let sent = try Socket.Send.to(
                sender.socket,
                from: message.span,
                address: receiver.address,
                addressLength: receiver.length
            )
            #expect(sent == 3)

            var received = Self.buffer(8)
            var span = received.mutableSpan
            let result = try Socket.Receive.from(receiver.socket, into: &span)
            #expect(result.count == 3)
            #expect(received.prefix(3).elementsEqual(message))
            #expect(result.address.ipv4?.port == sender.address.ipv4?.port)
        }

        @Test
        func `a datagram longer than the buffer is marked as truncated`() throws {
            let receiver = try Self.bound()
            let sender = try Self.bound()
            let message: [Byte] = [Byte](utf8: "abcde")
            _ = try Socket.Send.to(
                sender.socket,
                from: message.span,
                address: receiver.address,
                addressLength: receiver.length
            )
            _ = try Socket.Send.to(
                sender.socket,
                from: message.span,
                address: receiver.address,
                addressLength: receiver.length
            )

            var short: Socket.Receive.Datagram?
            let first = try [Byte](capacity: 2) { output in
                short = try Socket.Receive.datagram(receiver.socket, into: &output)
            }
            #expect(first == [Byte](utf8: "ab"))
            #expect(short?.isTruncated == true)

            var whole: Socket.Receive.Datagram?
            let second = try [Byte](capacity: 8) { output in
                whole = try Socket.Receive.datagram(receiver.socket, into: &output)
            }
            #expect(second == message)
            #expect(whole?.isTruncated == false)
            #expect(whole?.address.ipv4?.port == sender.address.ipv4?.port)
        }

        @Test
        func `a connected pair carries bytes and reports end after shutdown`() throws {
            let pair = try Socket.Pair.create()
            let message: [Byte] = [Byte](utf8: "hi")
            let sent = try Socket.Send.send(pair.first, from: message.span)
            #expect(sent == 2)

            var peeked = Self.buffer(4)
            var peekSpan = peeked.mutableSpan
            let seen = try Socket.Receive.receive(pair.second, into: &peekSpan, options: .peek)
            #expect(seen == 2)

            var received = Self.buffer(4)
            var span = received.mutableSpan
            let count = try Socket.Receive.receive(pair.second, into: &span)
            #expect(count == 2)
            #expect(received.prefix(2).elementsEqual(message))

            try Socket.Shutdown.shutdown(pair.first, how: .write)
            var rest = Self.buffer(4)
            var restSpan = rest.mutableSpan
            let end = try Socket.Receive.receive(pair.second, into: &restSpan)
            #expect(end == 0)
        }

        @Test
        func `shutting down an unconnected socket fails`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            #expect(throws: Socket.Shutdown.Error.self) {
                try Socket.Shutdown.shutdown(socket, how: .write)
            }
        }

        @Test
        func `a message header scatters and gathers a datagram`() throws {
            let receiver = try Self.bound()
            let sender = try Self.bound()
            try Socket.Connect.connect(sender.socket, address: receiver.address, length: receiver.length)

            var outgoing = [Byte](utf8: "xyz")
            var incoming = Self.buffer(3)
            var source = receiver.address

            try outgoing.withUnsafeMutableBytes { out in
                var segment = unsafe ISO.`9945`.Kernel.IO.Vector.Segment(out)
                try withUnsafeMutablePointer(to: &segment) { segment in
                    var header = Socket.Message.Header()
                    header.vectors = unsafe .init(pointer: segment, count: 1)
                    #expect(header.vectors.count == 1)
                    header.control = unsafe .init(pointer: nil)
                    let empty = unsafe header.control.pointer == nil
                    #expect(empty)
                    let sent = try Socket.Send.message(sender.socket, header: &header)
                    #expect(sent == 3)
                }
            }

            try incoming.withUnsafeMutableBytes { into in
                var segment = unsafe ISO.`9945`.Kernel.IO.Vector.Segment(into)
                try withUnsafeMutablePointer(to: &segment) { segment in
                    try unsafe source.withUnsafeMutableBytes { name, capacity in
                        var header = Socket.Message.Header()
                        header.vectors = unsafe .init(pointer: segment, count: 1)
                        header.name = unsafe .init(pointer: name, length: Address.Length(UInt(capacity)))
                        var control = [UInt8](repeating: 0, count: 64)
                        try control.withUnsafeMutableBytes { control in
                            header.control = unsafe .init(pointer: control)
                            let room = unsafe header.control.pointer?.count
                            #expect(room == 64)
                            let count = try Socket.Receive.message(receiver.socket, header: &header)
                            #expect(count == 3)
                        }
                        header.flags = .peek
                        #expect(header.flags == .peek)
                        let written = unsafe header.name.pointer == name
                        #expect(written)
                    }
                }
            }
            #expect(incoming == [Byte](utf8: "xyz"))
        }

        @Test
        func `a unix socket connects by path and names its peer`() throws {
            var process = [UInt8]()
            process.append(contentsOf: "/tmp/iso9945-\(getpid()).sock".utf8)
            let path = Swift::String(decoding: process, as: UTF8.self)
            _ = unsafe unlink(path)
            defer { _ = unsafe unlink(path) }

            let address = try Address.Unix(path: .init(path))
            let listener = try Socket.Create.create(domain: .unix, kind: .stream)
            try Socket.Bind.bind(listener, address: address)
            try Socket.Listen.listen(listener, backlog: 1)

            let client = try Socket.Create.create(domain: .unix, kind: .stream)
            try Socket.Connect.connect(client, address: address)

            let peer = try Socket.Name.peer(client)
            #expect(peer.address.unix?.path.description == path)
        }

        @Test
        func `an IPv4 socket refuses an IPv6 address`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            #expect(throws: Socket.Error.self) {
                try Socket.Bind.bind(socket, address: Address.IPv6.loopback(port: 0))
            }
            #expect(throws: Socket.Error.self) {
                try Socket.Connect.connect(socket, address: Address.IPv6.loopback(port: 1))
            }
        }

        @Test
        func `traffic that the kernel refuses is thrown as a socket error`() throws {
            let idle = try Socket.Create.create(domain: .inet, kind: .datagram)
            let message = [Byte](utf8: "a")
            var bytes = Self.buffer(1)

            #expect(throws: Socket.Error.self) {
                _ = try Socket.Send.send(idle, from: message.span)
            }
            #expect(throws: Socket.Error.self) {
                var header = Socket.Message.Header()
                _ = try Socket.Send.message(idle, header: &header)
            }
            #expect(throws: Socket.Error.self) {
                var span = bytes.mutableSpan
                _ = try Socket.Receive.receive(idle, into: &span, options: .dontWait)
            }
            #expect(throws: Socket.Error.self) {
                var span = bytes.mutableSpan
                _ = try Socket.Receive.from(idle, into: &span, options: .dontWait)
            }
            #expect(throws: Socket.Error.self) {
                var header = Socket.Message.Header()
                _ = try Socket.Receive.message(idle, header: &header, options: .dontWait)
            }

            let datagram = try Self.bound()
            let unix = try Address.Unix(path: "/tmp/socket")
            #expect(throws: Socket.Error.self) {
                _ = try Socket.Send.to(
                    idle,
                    from: message.span,
                    address: unix.storage,
                    addressLength: unix.length
                )
            }
            #expect(throws: Socket.Error.self) {
                try Socket.Bind.bind(datagram.socket, address: datagram.address, length: datagram.length)
            }
        }

        @Test
        func `an empty span still sends and takes one datagram`() throws {
            let receiver = try Self.bound()
            let sender = try Self.bound()
            let nothing = [Byte]()
            var room = [Byte]()

            _ = try Socket.Send.to(
                sender.socket,
                from: nothing.span,
                address: receiver.address,
                addressLength: receiver.length
            )
            var span = room.mutableSpan
            let first = try Socket.Receive.from(receiver.socket, into: &span)
            #expect(first.count == 0)

            try Socket.Connect.connect(sender.socket, address: receiver.address, length: receiver.length)
            let sent = try Socket.Send.send(sender.socket, from: nothing.span)
            #expect(sent == 0)
            var rest = room.mutableSpan
            let second = try Socket.Receive.receive(receiver.socket, into: &rest)
            #expect(second == 0)
        }

        @Test
        func `typed connect reaches an IPv4 listener`() throws {
            let listener = try Socket.Create.create(domain: .inet, kind: .stream)
            try Socket.Bind.bind(listener, address: Address.IPv4.any(port: 0))
            try Socket.Listen.listen(listener, backlog: 1)
            let port = try #require(try Socket.Name.local(listener).address.ipv4?.port)

            let client = try Socket.Create.create(domain: .inet, kind: .stream)
            try Socket.Connect.connect(client, address: Address.IPv4.loopback(port: port))
            #expect(try Socket.Name.peer(client).address.ipv4?.port == port)
        }

        @Test
        func `an option reads back what was set`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)

            let before: Bool = try Socket.Option.get(socket, level: .socket, name: .reuseAddress)
            #expect(!before)
            try Socket.Option.set(socket, level: .socket, name: .reuseAddress, to: .enabled)
            let after: Bool = try Socket.Option.get(socket, level: .socket, name: .reuseAddress)
            #expect(after)

            try Socket.Option.set(socket, level: .ip, name: .ipTimeToLive, value: 17)
            let hops: Int32 = try Socket.Option.get(socket, level: .ip, name: .ipTimeToLive)
            #expect(hops == 17)

            #expect(Int32(Socket.Option.Level(rawValue: SOL_SOCKET)) == SOL_SOCKET)
            #expect(Int32(Socket.Option.Name(rawValue: SO_TYPE)) == SO_TYPE)
            #expect(try Socket.getError(socket) == .posix(0))
        }
    }
#endif
