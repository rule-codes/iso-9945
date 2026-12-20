internal import ISO_9945_C_Library
import Memory

extension Memory.Map.Advice {

    // SOURCE: POSIX.1-2024, posix_madvise, POSIX_MADV_NORMAL
    public static var normal: Self {
        Self(rawValue: MADV_NORMAL)
    }

    // SOURCE: POSIX.1-2024, posix_madvise, POSIX_MADV_SEQUENTIAL
    public static var sequential: Self {
        Self(rawValue: MADV_SEQUENTIAL)
    }

    // SOURCE: POSIX.1-2024, posix_madvise, POSIX_MADV_RANDOM
    public static var random: Self {
        Self(rawValue: MADV_RANDOM)
    }

    // SOURCE: POSIX.1-2024, posix_madvise, POSIX_MADV_WILLNEED
    public static var willNeed: Self {
        Self(rawValue: MADV_WILLNEED)
    }

    // SOURCE: POSIX.1-2024, posix_madvise, POSIX_MADV_DONTNEED
    public static var dontNeed: Self {
        Self(rawValue: MADV_DONTNEED)
    }
}

extension Int32 {

    init(_ advice: Memory.Map.Advice) {
        self = advice.rawValue
    }
}
