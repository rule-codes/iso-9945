internal import ISO_9945_C_Library
public import Memory

extension Memory.Page {

    public static var size: Size {
        let value = sysconf(Int32(truncatingIfNeeded: _SC_PAGESIZE))
        guard let size = UInt(exactly: value), size > 0 else {
            preconditionFailure("sysconf(_SC_PAGESIZE) reported no page size")
        }
        return Size(_unchecked: Cardinal(size))
    }
}
