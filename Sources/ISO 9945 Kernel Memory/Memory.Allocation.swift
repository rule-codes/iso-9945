internal import ISO_9945_C_Library
import Memory

extension Memory.Allocation {

    public static var system: Memory.Allocation.Granularity {
        let pageSize = sysconf(Int32(truncatingIfNeeded: _SC_PAGESIZE))

        let alignment: Memory.Alignment
        do throws(Memory.Alignment.Error) {
            alignment = try Memory.Alignment(Cardinal(UInt(clamping: pageSize)))
        } catch {
            preconditionFailure("The system page size is a valid alignment: \(error)")
        }

        return Memory.Allocation.Granularity(_unchecked: alignment)
    }
}
