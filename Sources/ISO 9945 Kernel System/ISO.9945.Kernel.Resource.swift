internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel {

    public struct Resource: RawRepresentable, Sendable, Hashable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Resource {

    #if canImport(Glibc)
        private init(_ resource: __rlimit_resource) {
            self.init(rawValue: Int32(truncatingIfNeeded: resource.rawValue))
        }
    #else
        private init(_ resource: Int32) {
            self.init(rawValue: resource)
        }
    #endif
}

extension ISO.`9945`.Kernel.Resource {

    public static let core = Self(RLIMIT_CORE)

    public static let cpu = Self(RLIMIT_CPU)

    public static let data = Self(RLIMIT_DATA)

    public static let file = Self(RLIMIT_FSIZE)

    public static let descriptors = Self(RLIMIT_NOFILE)

    public static let stack = Self(RLIMIT_STACK)

    public static let address = Self(RLIMIT_AS)
}

extension Int32 {

    @inlinable
    public init(_ resource: ISO.`9945`.Kernel.Resource) {
        self = resource.rawValue
    }
}
