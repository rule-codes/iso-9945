public import Cardinal

extension ISO.`9945`.Kernel.Resource.Usage {

    public struct Faults: Sendable, Hashable {

        public var minor: Cardinal

        public var major: Cardinal

        public init(minor: Cardinal, major: Cardinal) {
            self.minor = minor
            self.major = major
        }
    }
}
