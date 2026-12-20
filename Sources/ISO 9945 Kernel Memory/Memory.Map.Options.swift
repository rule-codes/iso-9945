internal import ISO_9945_C_Library
import Memory

extension Memory.Map.Options {

    public static let shared = Self(rawValue: MAP_SHARED)

    public static let `private` = Self(rawValue: MAP_PRIVATE)

    public static let anonymous = Self(rawValue: MAP_ANON)

    public static let fixed = Self(rawValue: MAP_FIXED)
}

extension Int32 {

    init(_ options: Memory.Map.Options) {
        self = options.rawValue
    }
}
