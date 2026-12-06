extension ISO.`9945`.Kernel.Signal {

    public struct Number: RawRepresentable, Sendable, Equatable, Hashable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension Int32 {

    /// The C signal number `number` stands for.
    @inlinable
    public init(_ number: ISO.`9945`.Kernel.Signal.Number) {
        self = number.rawValue
    }
}
