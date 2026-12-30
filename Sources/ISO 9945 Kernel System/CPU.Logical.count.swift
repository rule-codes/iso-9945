public import CPU

internal import ISO_9945_C_Library

extension CPU.Logical {

    public static var count: Count {
        let value = sysconf(Int32(truncatingIfNeeded: _SC_NPROCESSORS_ONLN))
        guard value > 0, let count = UInt(exactly: value) else {
            return Count(_unchecked: Cardinal(1 as UInt))
        }
        return Count(_unchecked: Cardinal(count))
    }
}
