#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Option.Linger.Value Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test
        func `a linger interval reads back in whole seconds, rounded up`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            let before: Socket.Option.Linger = try Socket.Option.get(socket, level: .socket, name: .linger)
            #expect(before == .disabled)

            try Socket.Option.set(socket, level: .socket, name: .linger, value: .enabled(.milliseconds(1500)))
            let set: Socket.Option.Linger = try Socket.Option.get(socket, level: .socket, name: .linger)
            #expect(set == .enabled(.seconds(2)))

            try Socket.Option.set(socket, level: .socket, name: .linger, value: .enabled(.zero))
            let abortive: Socket.Option.Linger = try Socket.Option.get(socket, level: .socket, name: .linger)
            #expect(abortive == .enabled(.zero))

            try Socket.Option.set(socket, level: .socket, name: .linger, value: .disabled)
            let after: Socket.Option.Linger = try Socket.Option.get(socket, level: .socket, name: .linger)
            #expect(after == .disabled)
        }

        @Test
        func `a negative linger interval is refused`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            #expect(throws: Socket.Error.self) {
                try Socket.Option.set(socket, level: .socket, name: .linger, value: .enabled(.seconds(-1)))
            }
        }
    }
#endif
