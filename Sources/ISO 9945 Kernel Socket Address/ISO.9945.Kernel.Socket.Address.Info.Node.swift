extension ISO.`9945`.Kernel.Socket.Address.Info {

    public struct Node: Swift.Hashable {

        internal let text: Swift.String
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Info.Node {

    public init(_ text: some Swift.StringProtocol) throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) {
        let text = Swift.String(text)
        guard !text.isEmpty, !text.utf8.contains(0) else { throw .noName }
        self.text = text
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Info.Node: Swift.CustomStringConvertible {

    public var description: Swift.String { text }
}

extension ISO.`9945`.Kernel.Socket.Address.Info.Node: Swift.Sendable {}
