#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    import ISO_9945_C_Library

    @Suite struct `ISO.9945.Kernel.Socket.Message.Header Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test
        func `a header without parts has no name, no segments, no control and no flags`() {
            let header = Socket.Message.Header()
            let name = unsafe header.name.pointer == nil
            #expect(name)
            #expect(header.name.length == 0)
            let segments = unsafe header.vectors.pointer == nil
            #expect(segments)
            #expect(header.vectors.count == 0)
            let control = unsafe header.control.pointer == nil
            #expect(control)
            #expect(header.flags == [])
        }

        @Test
        func `more segments than memory holds are refused by the kernel`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
            var header = Socket.Message.Header()
            header.vectors = unsafe .init(pointer: nil, count: Cardinal(UInt.max))
            #if canImport(Darwin) || canImport(Musl)
                #expect(header.vectors.count == Cardinal(UInt(Int32.max)))
            #else
                #expect(header.vectors.count == Cardinal(UInt(Int.max)))
            #endif
            #expect(throws: Socket.Error(code: .posix(EMSGSIZE))) {
                try Socket.Send.message(socket, header: &header)
            }
        }
    }
#endif
