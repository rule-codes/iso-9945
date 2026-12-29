#if Socket && File
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    @Suite struct `ISO.9945.Kernel.Socket.Interface Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test
        func `the list holds the loopback interface with its addresses`() throws {
            let interfaces = try Socket.Interface.all()
            let loopback = try #require(
                interfaces.first { interface in
                    interface.assignments.contains { $0.address.ipv4?.address == .loopback }
                }
            )
            #expect(try loopback.index == .named(loopback.name))
            let assignment = try #require(loopback.assignments.first { $0.address.ipv4?.address == .loopback })
            #expect(assignment.netmask?.ipv4?.address == IETF.RFC.`791`.IPv4.Address(rawValue: 0xFF00_0000))
        }

        @Test
        func `a broadcast address lies in the network of its assignment`() throws {
            for assignment in try Socket.Interface.all().flatMap(\.assignments) {
                #expect(assignment.broadcast == nil || assignment.destination == nil)
                guard let address = assignment.address.ipv4?.address.rawValue,
                    let mask = assignment.netmask?.ipv4?.address.rawValue,
                    let broadcast = assignment.broadcast?.ipv4?.address.rawValue,
                    broadcast != 0
                else { continue }
                #expect(broadcast & mask == address & mask)
            }
        }

        @Test
        func `each interface is listed once`() throws {
            let names = try Socket.Interface.all().map(\.name)
            #expect(Set(names).count == names.count)
        }

        #if os(Linux)
            @Test
            func `the loopback interface of Linux takes no multicast`() throws {
                let loopback = try #require(try Socket.Interface.all().first { $0.name == "lo" })
                #expect(!loopback.isMulticast)
            }
        #endif
    }
#endif
