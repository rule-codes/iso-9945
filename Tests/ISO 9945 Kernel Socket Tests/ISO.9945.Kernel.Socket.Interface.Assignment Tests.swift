#if Socket && File
    import ISO_9945_Kernel_File
    @testable import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Interface.Assignment Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test(arguments: [0, 1, 2] as [Int32])
        func `an assignment has only the addresses that the system gives`(kind: Int32) {
            for isMasked in [true, false] {
                let assignment = Socket.Interface.Assignment(
                    address: Socket.Address.IPv4.loopback(port: 1).storage,
                    netmask: Socket.Address.IPv4.loopback(port: 2).storage,
                    peer: Socket.Address.IPv4.loopback(port: 3).storage,
                    isMasked: isMasked,
                    kind: kind
                )
                #expect(assignment.address.ipv4?.port == 1)
                #expect(assignment.netmask?.ipv4?.port == (isMasked ? 2 : nil))
                #expect(assignment.broadcast?.ipv4?.port == (kind == 1 ? 3 : nil))
                #expect(assignment.destination?.ipv4?.port == (kind == 2 ? 3 : nil))
            }
        }
    }
#endif
