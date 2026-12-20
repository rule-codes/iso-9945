internal import ISO_9945_C_Library
import Memory

extension Memory.Map.Sync.Options {

    public static let sync = Self(rawValue: MS_SYNC)

    public static let async = Self(rawValue: MS_ASYNC)

    public static let invalidate = Self(rawValue: MS_INVALIDATE)
}

extension Int32 {

    @inlinable
    public init(_ options: Memory.Map.Sync.Options) {
        self = options.rawValue
    }
}
