#if Socket
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    extension ISO.`9945`.Kernel.Socket {
        enum Test {
            @Suite struct Unit {
                static func sealed(_ descriptor: borrowing ISO.`9945`.Kernel.Descriptor) -> Bool {
                    fcntl(descriptor._rawValue, F_GETFD) & FD_CLOEXEC != 0
                }
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Test.Unit {

        @Test
        func `a program that a child executes does not get a socket`() throws {
            let listener = try ISO.`9945`.Kernel.Socket.Create.create(domain: .inet, kind: .stream)
            let listening = Self.sealed(listener)
            #expect(listening)
            try ISO.`9945`.Kernel.Socket.Bind.bind(listener, address: ISO.`9945`.Kernel.Socket.Address.IPv4.loopback(port: 0))
            try ISO.`9945`.Kernel.Socket.Listen.listen(listener, backlog: .max)

            let client = try ISO.`9945`.Kernel.Socket.Create.create(domain: .inet, kind: .stream)
            let local = try ISO.`9945`.Kernel.Socket.Name.local(listener)
            try ISO.`9945`.Kernel.Socket.Connect.connect(client, address: local.address, length: local.length)
            let accepted = try ISO.`9945`.Kernel.Socket.Accept.accept(listener)
            let arrived = Self.sealed(accepted.descriptor)
            #expect(arrived)

            let pair = try ISO.`9945`.Kernel.Socket.Pair.create()
            let one = Self.sealed(pair.first)
            #expect(one)
            let other = Self.sealed(pair.second)
            #expect(other)
        }
    }
#endif
