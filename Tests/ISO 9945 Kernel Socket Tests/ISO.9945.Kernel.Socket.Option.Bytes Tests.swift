#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Option.Bytes Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test
        func `an option is set from its bytes and read back as bytes`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            var on: Int32 = 1
            try withUnsafeBytes(of: &on) { bytes in
                try unsafe Socket.Option.set(socket, level: .socket, name: .keepAlive, from: bytes)
            }
            let typed: Bool = try Socket.Option.get(socket, level: .socket, name: .keepAlive)
            #expect(typed)
            var room: (Int32, Int32) = (0, -1)
            let count = try withUnsafeMutableBytes(of: &room) { bytes in
                try unsafe Socket.Option.get(socket, level: .socket, name: .keepAlive, into: bytes)
            }
            #expect(count == 4)
            #expect(room.0 != 0)
            #expect(room.1 == -1)
        }

        @Test
        func `an option with too few bytes is refused`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .stream)
            #expect(throws: Socket.Error(code: .posix(22))) {
                try unsafe Socket.Option.set(
                    socket,
                    level: .socket,
                    name: .keepAlive,
                    from: UnsafeRawBufferPointer(start: nil, count: 0)
                )
            }
        }
    }
#endif
