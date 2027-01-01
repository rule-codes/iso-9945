#if Socket && File
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension ISO.`9945`.Kernel.Socket.Traffic {
        @Test(.hang)
        func `an empty datagram is sent and received`() throws {
            let receiver = try Self.bound()
            let sender = try Self.bound()
            _ = try Socket.Send.to(
                sender.socket,
                from: Swift::Span<Byte>(),
                address: receiver.address,
                addressLength: receiver.length
            )
            var span = MutableSpan<Byte>()
            let result = try Socket.Receive.from(receiver.socket, into: &span)
            #expect(result.count == 0)

            try Socket.Connect.connect(sender.socket, address: receiver.address, length: receiver.length)
            try Socket.Connect.connect(receiver.socket, address: sender.address, length: sender.length)
            #expect(try Socket.Send.send(sender.socket, from: Swift::Span<Byte>()) == 0)
            #expect(try Socket.Receive.receive(receiver.socket, into: &span) == 0)
        }
    }
#endif
