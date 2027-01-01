import ISO_9945_Kernel_Test_Support
import Testing

@Suite struct `ISO.9945.Kernel.Socket.Address.Info Tests` {
    typealias Address = ISO.`9945`.Kernel.Socket.Address

    static func info(
        family: Address.Family = .inet,
        kind: ISO.`9945`.Kernel.Socket.Kind = .stream,
        protocol: Int32 = 6,
        port: IETF.RFC.`768`.Port = 80,
        length: Address.Length = Address.IPv4.size,
        canonical: String? = nil
    ) -> Address.Info {
        Address.Info(
            family: family,
            kind: kind,
            protocol: `protocol`,
            address: Address.IPv4.loopback(port: port).storage,
            length: length,
            canonical: canonical
        )
    }

    @Test
    func `two entries are equal only when every part is`() {
        #expect(Self.info() == Self.info())
        #expect(Self.info() != Self.info(family: .inet6))
        #expect(Self.info() != Self.info(kind: .datagram))
        #expect(Self.info() != Self.info(protocol: 17))
        #expect(Self.info() != Self.info(port: 81))
        #expect(Self.info() != Self.info(length: Address.IPv6.size))
        #expect(Self.info() != Self.info(canonical: "localhost"))
    }

    @Test
    func `an address is compared over its length alone`() {
        let short = Address.Length(UInt(2))
        #expect(Self.info(length: short) == Self.info(port: 81, length: short))
        let whole = Address.Storage.size
        #expect(Self.info(length: whole) == Self.info(length: whole))
        let longer = Address.Length(UInt(whole) + 1)
        #expect(Self.info(length: longer) != Self.info(length: longer))
        let longest = Address.Length(UInt.max)
        #expect(Self.info(length: longest) != Self.info(length: longest))
    }

    @Test
    func `a node is written as the name it was made from`() throws {
        let node = try Address.Info.Node("host.example")
        #expect(node.description == "host.example")
    }

    @Test
    func `a resolved entry has the whole address of its host and service`() throws {
        let list = try Address.Info.List.get(
            node: .init("127.0.0.1"),
            service: "80",
            hints: .init(options: [.numericHost, .numericService], family: .inet, kind: .stream, protocol: 6)
        )
        #expect(list.entries == [Self.info()])
    }
}
