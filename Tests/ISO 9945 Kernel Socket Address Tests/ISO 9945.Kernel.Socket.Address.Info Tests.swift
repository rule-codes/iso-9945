import ISO_9945_Kernel_Test_Support
import Testing

enum `ISO 9945.Kernel.Socket.Address.Info Tests` {}

extension `ISO 9945.Kernel.Socket.Address.Info Tests` {
    @Suite
    struct `Socket Address Info Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `ISO 9945.Kernel.Socket.Address.Info Tests`.`Socket Address Info Tests`.Unit {
    @Test
    func `error message is non empty and codes round trip`() {
        let error = ISO.`9945`.Kernel.Socket.Address.Info.Error.noName
        #expect(!error.message.isEmpty)
        #expect(ISO.`9945`.Kernel.Socket.Address.Info.Error(code: error.code) == .noName)
    }
}

extension `ISO 9945.Kernel.Socket.Address.Info Tests`.`Socket Address Info Tests`.`Edge Case` {
    @Test
    func `non numeric garbage under numericHost throws noName`() {
        do throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) {
            _ = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
                node: .init("definitely-not-numeric.invalid"),
                hints: .init(options: .numericHost, family: .inet)
            )
            Issue.record("Expected a host-resolution failure")
        } catch {
            #expect(error == .noName)
        }
    }

    @Test
    func `storage typed downcast returns nil for the wrong family`() throws(ISO.`9945`.Kernel.Socket
        .Address.Info.Error)
    {
        let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
            node: .init("127.0.0.1"),
            hints: .init(options: .numericHost, family: .inet, kind: .stream)
        )
        guard let entry = list.entries.first else {
            Issue.record("Expected at least one entry")
            return
        }
        let missing = entry.address.ipv6 == nil
        #expect(missing)
    }
}

extension `ISO 9945.Kernel.Socket.Address.Info Tests`.`Socket Address Info Tests`.Integration {
    @Test
    func `numeric IPv4 host resolves to one owned inet entry`() throws(ISO.`9945`.Kernel.Socket
        .Address.Info.Error)
    {
        let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
            node: .init("127.0.0.1"),
            hints: .init(
                options: .numericHost,
                family: .inet,
                kind: .stream
            )
        )
        let entries = list.entries

        guard let entry = entries.first else {
            Issue.record("Expected at least one entry")
            return
        }
        #expect(entry.family == .inet)
        #expect(entry.kind == .stream)
        guard let typed = entry.address.ipv4 else {
            Issue.record("Expected an IPv4 downcast")
            return
        }
        #expect(typed.address == .loopback)
    }

    @Test
    func `numeric IPv6 loopback resolves to one owned inet6 entry`() throws(ISO.`9945`.Kernel.Socket
        .Address.Info.Error)
    {
        let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
            node: .init("::1"),
            hints: .init(
                options: .numericHost,
                family: .inet6,
                kind: .stream
            )
        )
        let entries = list.entries

        guard let entry = entries.first else {
            Issue.record("Expected at least one entry")
            return
        }
        #expect(entry.family == .inet6)
        guard let typed = entry.address.ipv6 else {
            Issue.record("Expected an IPv6 downcast")
            return
        }
        let segments = typed.segments
        #expect(segments.0 == 0)
        #expect(segments.1 == 0)
        #expect(segments.2 == 0)
        #expect(segments.3 == 0)
        #expect(segments.4 == 0)
        #expect(segments.5 == 0)
        #expect(segments.6 == 0)
        #expect(segments.7 == 1)
    }

    @Test
    func `family hint filters entries to the requested family`() throws(ISO.`9945`.Kernel.Socket
        .Address.Info.Error)
    {
        let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
            node: .init("127.0.0.1"),
            hints: .init(options: .numericHost, family: .inet, kind: .stream)
        )
        for entry in list.entries {
            #expect(entry.family == .inet)
        }
    }

    @Test
    func `entries preserve chain order across repeated resolution`() throws(ISO.`9945`.Kernel.Socket
        .Address.Info.Error)
    {
        let first = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
            node: .init("127.0.0.1"),
            hints: .init(options: .numericHost, family: .inet, kind: .stream)
        ).entries
        let second = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
            node: .init("127.0.0.1"),
            hints: .init(options: .numericHost, family: .inet, kind: .stream)
        ).entries
        #expect(first == second)
    }

    @Test
    func `repeated list creation and destruction frees every chain`() throws(ISO.`9945`.Kernel.Socket
        .Address.Info.Error)
    {
        for _ in 0..<128 {
            let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
                node: .init("127.0.0.1"),
                hints: .init(options: .numericHost, family: .inet, kind: .stream)
            )
            #expect(!list.entries.isEmpty)
        }
    }
}

extension `ISO 9945.Kernel.Socket.Address.Info Tests`.`Socket Address Info Tests`.`Edge Case` {
    @Test(arguments: ["", "127.0.0.1\u{0}.invalid"])
    func `a node name that C cannot hold whole throws noName`(_ text: String) {
        #expect(throws: ISO.`9945`.Kernel.Socket.Address.Info.Error.noName) {
            try ISO.`9945`.Kernel.Socket.Address.Info.Node(text)
        }
    }

    @Test
    func `a scoped IPv6 node name keeps its zone`() throws {
        let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(
            node: .init("fe80::1%1"),
            hints: .init(options: .numericHost, family: .inet6, kind: .stream)
        )
        #expect(list.entries.first?.address.ipv6?.scopeId == 1)
    }
}
