#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Interface.Index Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test
        func `a name that no interface has gives no index`() {
            #expect(throws: Socket.Error.self) {
                _ = try Socket.Interface.Index.named("iso9945-none")
            }
            #expect(UInt32(Socket.Interface.Index.any) == 0)
        }
    }
#endif
