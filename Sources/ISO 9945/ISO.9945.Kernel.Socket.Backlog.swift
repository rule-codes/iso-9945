extension ISO.`9945`.Kernel.Socket {

    public struct Backlog: RawRepresentable, Sendable, Equatable, Hashable {
        public let rawValue: Int32

        @inlinable
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        @inlinable
        public init(_ value: Int32) {
            self.rawValue = value
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Backlog {

    public static let `default` = Self(128)

    public static let small = Self(16)

    public static let large = Self(4096)
}

extension ISO.`9945`.Kernel.Socket.Backlog: ExpressibleByIntegerLiteral {
    @inlinable
    public init(integerLiteral value: Int32) {
        self.rawValue = value
    }
}

extension ISO.`9945`.Kernel.Socket.Backlog: CustomStringConvertible {
    public var description: Swift::String {
        "\(rawValue)"
    }
}

extension Int32 {

    /// The C value `backlog` stands for.
    @inlinable
    public init(_ backlog: ISO.`9945`.Kernel.Socket.Backlog) {
        self = backlog.rawValue
    }
}
