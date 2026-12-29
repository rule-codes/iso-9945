#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    import ISO_9945_C_Library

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

        @Test
        func `a time limit is rounded up to the next microsecond and second`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            let limits: [(Duration, Duration)] = [
                (.seconds(2) - .nanoseconds(1), .seconds(2)),
                (.seconds(2) - .microseconds(1), .seconds(2)),
                (.seconds(2), .seconds(2)),
                (.milliseconds(1500), .milliseconds(1500)),
            ]
            for (asked, atLeast) in limits {
                try Socket.Option.set(socket, level: .socket, name: .receiveTimeout, value: asked)
                let limit: Duration = try Socket.Option.get(socket, level: .socket, name: .receiveTimeout)
                #expect(limit >= atLeast - .microseconds(1))
                #expect(limit <= atLeast + .milliseconds(10))
            }
        }

        @Test
        func `a time limit whose seconds do not fit is refused and the longest one is taken`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            let longest = Duration.seconds(Int64.max)
            try Socket.Option.set(socket, level: .socket, name: .receiveTimeout, value: longest)
            for tooLong in [longest + .seconds(1), longest + longest] {
                #expect(throws: Socket.Error(code: .posix(EDOM))) {
                    try Socket.Option.set(socket, level: .socket, name: .receiveTimeout, value: tooLong)
                }
            }
            #expect(throws: Socket.Error(code: .posix(EINVAL))) {
                try Socket.Option.set(socket, level: .socket, name: .receiveTimeout, value: .zero - longest - longest)
            }
        }

        @Test
        func `an option that the kernel does not know is refused`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            let unknown = Socket.Option.Name(rawValue: -1)
            #expect(throws: Socket.Error(code: .posix(ENOPROTOOPT))) {
                let _: Duration = try Socket.Option.get(socket, level: .socket, name: unknown)
            }
            #expect(throws: Socket.Error(code: .posix(ENOPROTOOPT))) {
                try Socket.Option.set(socket, level: .socket, name: unknown, value: Duration.seconds(1))
            }
        }
    }
#endif
