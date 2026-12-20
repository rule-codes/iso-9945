internal import ISO_9945_C_Library
import Memory

extension Memory.Lock.All.Options {

    public static let current = Self(rawValue: MCL_CURRENT)

    public static let future = Self(rawValue: MCL_FUTURE)
}

extension Int32 {

    @inlinable
    public init(_ options: Memory.Lock.All.Options) {
        self = options.rawValue
    }
}
