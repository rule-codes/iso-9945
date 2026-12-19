extension ISO.`9945`.Kernel.Socket.Address.Unix {

    public struct Path: Sendable, Hashable {

        public let rawValue: Swift::String

        public init(_ rawValue: Swift::String) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Unix.Path {

    public static var empty: Self { Self("") }

    public var isEmpty: Bool { rawValue.isEmpty }

    public var utf8: Swift::String.UTF8View { rawValue.utf8 }
}

extension ISO.`9945`.Kernel.Socket.Address.Unix.Path: ExpressibleByStringLiteral {
    public init(stringLiteral value: Swift::String) {
        self.init(value)
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Unix.Path: CustomStringConvertible {
    public var description: Swift::String { rawValue }
}
