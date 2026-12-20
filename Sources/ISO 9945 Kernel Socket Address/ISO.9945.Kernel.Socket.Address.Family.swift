internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Socket.Address {

    public struct Family: RawRepresentable, Sendable, Equatable, Hashable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Family {

    public static let inet = Self(rawValue: Int32(AF_INET))

    public static let inet6 = Self(rawValue: Int32(AF_INET6))

    public static let unix = Self(rawValue: Int32(AF_UNIX))

    public static let unspecified = Self(rawValue: Int32(AF_UNSPEC))
}

extension Int32 {

    @inlinable
    public init(_ family: ISO.`9945`.Kernel.Socket.Address.Family) {
        self = family.rawValue
    }
}
