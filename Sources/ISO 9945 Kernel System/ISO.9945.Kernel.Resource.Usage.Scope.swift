internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Resource.Usage {

    public struct Scope: RawRepresentable, Sendable, Hashable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Resource.Usage.Scope {

    #if canImport(Glibc)
        private init(_ who: __rusage_who) {
            self.init(rawValue: who.rawValue)
        }
    #else
        private init(_ who: Int32) {
            self.init(rawValue: who)
        }
    #endif
}

extension ISO.`9945`.Kernel.Resource.Usage.Scope {

    public static let process = Self(RUSAGE_SELF)

    public static let children = Self(RUSAGE_CHILDREN)
}

extension Int32 {

    internal init(_ scope: ISO.`9945`.Kernel.Resource.Usage.Scope) {
        self = scope.rawValue
    }
}
