import ISO_9945_Kernel_Test_Support
import Testing

@Suite struct `ISO.9945.Kernel.Socket.Address.Info.Error Tests` {
    typealias Info = ISO.`9945`.Kernel.Socket.Address.Info

    static let named: [Info.Error] = [
        .again, .badFlags, .fail, .family, .memory, .noName, .overflow, .service, .socketType,
    ]

    @Test
    func `each named error has its own code and text`() {
        #expect(Set(Self.named.map(\.code)).count == Self.named.count)
        #expect(Set(Self.named.map(\.message)).count == Self.named.count)
        for error in Self.named {
            #expect(Info.Error(code: error.code) == error)
            #expect(error.description == error.message)
        }
    }

    @Test
    func `a system error keeps the error number and shows it`() {
        let error = Info.Error.system(.posix(5))
        #expect(error.description == "\(error.message): \(Error::Error.Code.posix(5))")
        guard case .system = Info.Error(code: error.code) else {
            Issue.record("the code of a system error gives another error")
            return
        }
    }

    @Test
    func `an unknown code is kept`() {
        #expect(Info.Error(code: 12_345) == .unknown(12_345))
        #expect(Info.Error.unknown(12_345).code == 12_345)
        #expect(!Info.Error.unknown(12_345).message.isEmpty)
    }

    @Test
    func `a hint reaches the resolver`() {

        #expect(throws: Info.Error.family) {
            _ = try Info.List.get(node: .init("127.0.0.1"), hints: .init(family: .init(rawValue: 12_345)))
        }
        #if canImport(Darwin)
            let kind = Info.Error.unknown(12)
        #else
            let kind = Info.Error.socketType
        #endif
        #expect(throws: kind) {
            _ = try Info.List.get(node: .init("127.0.0.1"), hints: .init(kind: .init(rawValue: 12_345)))
        }
        #if canImport(Darwin)
            #expect(throws: Never.self) {
                _ = try Info.List.get(node: .init("127.0.0.1"), hints: .init(options: .init(rawValue: 1 << 30)))
            }
        #else
            #expect(throws: Info.Error.badFlags) {
                _ = try Info.List.get(node: .init("127.0.0.1"), hints: .init(options: .init(rawValue: 1 << 30)))
            }
        #endif
    }
}
