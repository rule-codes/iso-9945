import ISO_9945_Kernel_Test_Support
import Testing

enum `ISO 9945.Kernel.Socket.Address.IPv6 Tests` {}

extension `ISO 9945.Kernel.Socket.Address.IPv6 Tests` {
    @Suite
    struct `IPv6 Socket Address Tests` {
        @Test
        func `host order segments round trip with metadata`() {
            let segments: (UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16) =
                (0x2001, 0x0db8, 0, 1, 2, 3, 4, 5)
            let address = ISO.`9945`.Kernel.Socket.Address.IPv6(
                segments: segments,
                port: 8443,
                flowInfo: 7,
                scopeId: 9
            )

            #expect(address.segments.0 == segments.0)
            #expect(address.segments.1 == segments.1)
            #expect(address.segments.2 == segments.2)
            #expect(address.segments.3 == segments.3)
            #expect(address.segments.4 == segments.4)
            #expect(address.segments.5 == segments.5)
            #expect(address.segments.6 == segments.6)
            #expect(address.segments.7 == segments.7)
            #expect(address.port == 8443)
            #expect(address.flowInfo == 7)
            #expect(address.scopeId == 9)
        }
    }
}

extension `ISO 9945.Kernel.Socket.Address.IPv6 Tests` {
    @Suite
    struct `Socket Address Field Tests` {
        @Test
        func `the fields of an IPv6 address are those last set`() {
            var address = ISO.`9945`.Kernel.Socket.Address.IPv6.any(port: 80)
            address.port = 443
            address.flowInfo = 7
            address.scopeId = 3
            #expect(address.family == .inet6)
            #expect(address.port == 443)
            #expect(address.flowInfo == 7)
            #expect(address.scopeId == 3)

            let stored = address.storage
            #expect(stored.family == .inet6)
            #expect(stored.ipv6?.port == 443)
            #expect(ISO.`9945`.Kernel.Socket.Address.IPv6.size <= ISO.`9945`.Kernel.Socket.Address.Storage.size)
        }

        @Test
        func `the fields of an IPv4 address are those last set`() {
            var address = ISO.`9945`.Kernel.Socket.Address.IPv4.any(port: 80)
            address.port = 443
            address.address = .loopback
            #expect(address.family == .inet)
            #expect(address == .loopback(port: 443))
        }

        @Test
        func `a unix address keeps its path through the generic storage`() throws {
            let address = try ISO.`9945`.Kernel.Socket.Address.Unix(path: "/tmp/socket")
            #expect(address.family == .unix)
            #expect(address.length < ISO.`9945`.Kernel.Socket.Address.Unix.size)
            #expect(address.storage.unix?.path == "/tmp/socket")
            #expect(address.storage.ipv4 == nil)
            #expect(address.path.description == "/tmp/socket")
        }

        @Test
        func `a resolution error describes itself with the text of the resolver`() {
            let error = ISO.`9945`.Kernel.Socket.Address.Info.Error.noName
            #expect(error.description == error.message)
            #expect(ISO.`9945`.Kernel.Socket.Address.Info.Error(code: error.code) == error)
        }

        @Test
        func `a numeric host resolves with a service`() throws {
            let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(node: .init("127.0.0.1"), service: "80")
            #expect(list.entries.contains { $0.address.ipv4?.port == 80 })
        }
    }
}

extension `ISO 9945.Kernel.Socket.Address.IPv6 Tests` {
    @Suite
    struct `Canonical Name Tests` {
        @Test
        func `a canonical name is given when it is asked for`() throws {
            let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
                node: .init("localhost"),
                hints: .init(options: .canonicalName)
            )
            #expect(list.entries.first?.canonical != nil)
        }
    }
}
