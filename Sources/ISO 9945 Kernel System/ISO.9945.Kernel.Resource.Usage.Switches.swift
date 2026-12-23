public import Cardinal

extension ISO.`9945`.Kernel.Resource.Usage {

    public struct Switches: Sendable, Hashable {

        public var voluntary: Cardinal

        public var involuntary: Cardinal

        public init(voluntary: Cardinal, involuntary: Cardinal) {
            self.voluntary = voluntary
            self.involuntary = involuntary
        }
    }
}
