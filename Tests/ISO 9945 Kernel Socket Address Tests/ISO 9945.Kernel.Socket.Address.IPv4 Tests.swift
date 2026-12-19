import ISO_9945_Kernel_Test_Support
import Testing

enum `ISO 9945.Kernel.Socket.Address.IPv4 Tests` {}

extension `ISO 9945.Kernel.Socket.Address.IPv4 Tests` {
    @Suite
    struct `IPv4 Socket Address Tests` {
        @Test
        func `typed address and port round trip in host order`() {
            let address = ISO.`9945`.Kernel.Socket.Address.IPv4(
                address: IETF.RFC.`791`.IPv4.Address(rawValue: 0xC0A8_0001),
                port: 8080
            )
            #expect(address.address.rawValue == 0xC0A8_0001)
            #expect(address.port.rawValue == 8080)
        }

        @Test
        func `loopback is the loopback address`() {
            let address = ISO.`9945`.Kernel.Socket.Address.IPv4.loopback(port: .https)
            #expect(address.address == .loopback)
            #expect(address.port == .https)
            #expect(address.storage.ipv4 == address)
        }
    }
}

extension `ISO 9945.Kernel.Socket.Address.IPv4 Tests` {
    @Suite
    struct `Unix Socket Address Tests` {
        @Test
        func `path round trips, the empty path included`() throws(ISO.`9945`.Kernel.Socket.Address.Unix.Error) {
            #expect(try ISO.`9945`.Kernel.Socket.Address.Unix(path: "/tmp/socket").path == "/tmp/socket")
            #expect(try ISO.`9945`.Kernel.Socket.Address.Unix(path: .empty).path.isEmpty)
        }
    }
}
