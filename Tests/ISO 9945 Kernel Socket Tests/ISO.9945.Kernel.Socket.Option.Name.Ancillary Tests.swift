#if Socket
    import ISO_9945_Kernel_Socket
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Option.Name.Ancillary Tests` {

        @Test
        func `each piece of ancillary data is asked for by an option of its own`() {
            let names: [ISO.`9945`.Kernel.Socket.Option.Name] = [
                .ipReceiveTypeOfService, .ipPacketInformation, .ipv6ReceiveTrafficClass, .ipv6ReceivePacketInformation,
            ]

            #expect(Set(names.map(\.rawValue)).count == names.count)
        }
    }
#endif
