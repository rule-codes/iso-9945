internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Resource {

    public struct Limit: Sendable, Hashable {

        public var current: UInt64

        public var maximum: UInt64

        public init(current: UInt64, maximum: UInt64) {
            self.current = current
            self.maximum = maximum
        }
    }
}

extension ISO.`9945`.Kernel.Resource.Limit {

    public static var infinity: UInt64 {
        #if canImport(Darwin)
            UInt64(Int64.max)
        #else
            UInt64.max
        #endif
    }
}

extension ISO.`9945`.Kernel.Resource.Limit {

    public static func get(
        _ resource: ISO.`9945`.Kernel.Resource
    ) throws(Error) -> Self {
        var limit = rlimit()
        guard unsafe ISO_9945_C_Library::getrlimit(Int32(resource), &limit) == 0 else {
            throw Error(code: .posix(errno))
        }
        return Self(current: UInt64(limit.rlim_cur), maximum: UInt64(limit.rlim_max))
    }

    public static func set(
        _ limit: Self,
        for resource: ISO.`9945`.Kernel.Resource
    ) throws(Error) {
        var value = rlimit(rlim_cur: rlim_t(limit.current), rlim_max: rlim_t(limit.maximum))
        guard unsafe ISO_9945_C_Library::setrlimit(Int32(resource), &value) == 0 else {
            throw Error(code: .posix(errno))
        }
    }
}
