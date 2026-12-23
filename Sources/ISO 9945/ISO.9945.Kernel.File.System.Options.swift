extension ISO.`9945`.Kernel.File.System {

    public struct Options: OptionSet, Sendable, Hashable {
        public let rawValue: UInt64

        public init(rawValue: UInt64) {
            self.rawValue = rawValue
        }
    }
}
