internal import ISO_9945_C_Library
import Memory

extension Memory.Allocation {

    public static var system: Memory.Allocation.Granularity {
        let raw = sysconf(Int32(_SC_PAGESIZE))

        let pageSize = raw > 0 ? Int(raw) : 4096

        do throws(Memory.Alignment.Error) {
            return Memory.Allocation.Granularity(_unchecked: try Memory.Alignment(Cardinal(UInt(clamping: pageSize))))
        } catch {
            preconditionFailure("The system page size is a valid alignment: \(error)")
        }
    }
}
