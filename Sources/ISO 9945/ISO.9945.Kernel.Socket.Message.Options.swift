extension ISO.`9945`.Kernel.Socket.Message {

    public struct Options: OptionSet, Sendable {

        public let rawValue: Int32

        @inlinable
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension Int32 {

    @inlinable
    public init(_ options: ISO.`9945`.Kernel.Socket.Message.Options) {
        self = options.rawValue
    }
}

extension ISO.`9945`.Kernel.Socket.Message.Options: Swift.Hashable {}
