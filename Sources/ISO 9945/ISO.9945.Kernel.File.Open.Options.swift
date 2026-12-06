extension ISO.`9945`.Kernel.File.Open {

    public struct Options: OptionSet, Sendable, Hashable {

        public let rawValue: Int32

        @inlinable
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension Int32 {

    /// The C value `options` stands for.
    @inlinable
    public init(_ options: ISO.`9945`.Kernel.File.Open.Options) {
        self = options.rawValue
    }
}
