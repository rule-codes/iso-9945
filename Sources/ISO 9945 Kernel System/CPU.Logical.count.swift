public import CPU

internal import ISO_9945_C_Library

extension CPU.Logical {

    public static var count: Count {
        let value = sysconf(Int32(truncatingIfNeeded: _SC_NPROCESSORS_ONLN))
        return Count(_unchecked: Cardinal(Swift.max(UInt(clamping: value), 1)))
    }
}
