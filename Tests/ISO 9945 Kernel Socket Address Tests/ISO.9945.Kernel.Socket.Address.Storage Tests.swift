import ISO_9945_Kernel_Test_Support
import Testing

@Suite struct `ISO.9945.Kernel.Socket.Address.Storage Tests` {
    typealias Address = ISO.`9945`.Kernel.Socket.Address

    @Test
    func `an address comes back from its storage whole, and as no other family`() throws {
        let ipv4 = Address.IPv4(address: IETF.RFC.`791`.IPv4.Address(rawValue: 0xC0A8_0001), port: 8080)
        #expect(ipv4.storage.ipv4 == ipv4)
        #expect(ipv4 != .loopback(port: 8080))
        #expect(ipv4 != Address.IPv4(address: ipv4.address, port: 80))
        let noIPv6 = ipv4.storage.ipv6 == nil
        #expect(noIPv6)
        let noPath = ipv4.storage.unix == nil
        #expect(noPath)

        let segments: (UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16) =
            (0x0102, 0x0304, 0x0506, 0x0708, 0x090A, 0x0B0C, 0x0D0E, 0x0F10)
        let stored = try #require(Address.IPv6(segments: segments, port: 1, flowInfo: 2, scopeId: 3).storage.ipv6)
        let octets = withUnsafeBytes(of: stored.octets) { unsafe Array($0) }
        #expect(octets == Array(1...16))
        #expect(stored.segments.7 == 0x0F10)
        #expect(stored.port == 1)
        #expect(stored.flowInfo == 2)
        #expect(stored.scopeId == 3)
        #expect(stored.storage.ipv4 == nil)
    }

    @Test
    func `an empty storage has no family, and shows all its bytes`() {
        var storage = Address.Storage()
        #expect(storage.family == .unspecified)
        #expect(storage.ipv4 == nil)
        let read = unsafe storage.withUnsafeBytes { _, count in count }
        #expect(UInt(read) == UInt(Address.Storage.size))
        let written = unsafe storage.withUnsafeMutableBytes { _, count in count }
        #expect(written == read)
    }

    @Test
    func `the loopback address of IPv6 ends in one`() {
        let octets = withUnsafeBytes(of: Address.IPv6.loopback(port: 0).octets) { unsafe Array($0) }
        #expect(octets == Array(repeating: 0, count: 15) + [1])
        #expect(Address.IPv6.any(port: 9).port == 9)
        #expect(Int32(Address.Family.inet6) == Address.Family.inet6.rawValue)
        #expect(Int32(ISO.`9945`.Kernel.Socket.Kind.stream) == ISO.`9945`.Kernel.Socket.Kind.stream.rawValue)
    }
}
