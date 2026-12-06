import Memory

#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension Memory.Lock.All.Options {

    public static let current = Self(rawValue: MCL_CURRENT)

    public static let future = Self(rawValue: MCL_FUTURE)
}

extension Int32 {

    /// The C value `options` stands for.
    @inlinable
    public init(_ options: Memory.Lock.All.Options) {
        self = options.rawValue
    }
}
