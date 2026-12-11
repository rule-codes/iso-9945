#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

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
        guard unsafe Self.getrlimit(resource, &limit) == 0 else {
            throw Error(code: .posix(errno))
        }
        return Self(current: UInt64(limit.rlim_cur), maximum: UInt64(limit.rlim_max))
    }

    public static func set(
        _ limit: Self,
        for resource: ISO.`9945`.Kernel.Resource
    ) throws(Error) {
        var value = rlimit(rlim_cur: rlim_t(limit.current), rlim_max: rlim_t(limit.maximum))
        guard unsafe Self.setrlimit(resource, &value) == 0 else {
            throw Error(code: .posix(errno))
        }
    }
}

extension ISO.`9945`.Kernel.Resource.Limit {

    private static func getrlimit(
        _ resource: ISO.`9945`.Kernel.Resource,
        _ limit: UnsafeMutablePointer<rlimit>
    ) -> Int32 {
        #if canImport(Glibc)
            unsafe Glibc.getrlimit(__rlimit_resource_t(UInt32(resource.rawValue)), limit)
        #elseif canImport(Musl)
            unsafe Musl.getrlimit(resource.rawValue, limit)
        #else
            unsafe Darwin.getrlimit(resource.rawValue, limit)
        #endif
    }

    private static func setrlimit(
        _ resource: ISO.`9945`.Kernel.Resource,
        _ limit: UnsafeMutablePointer<rlimit>
    ) -> Int32 {
        #if canImport(Glibc)
            unsafe Glibc.setrlimit(__rlimit_resource_t(UInt32(resource.rawValue)), limit)
        #elseif canImport(Musl)
            unsafe Musl.setrlimit(resource.rawValue, limit)
        #else
            unsafe Darwin.setrlimit(resource.rawValue, limit)
        #endif
    }
}
