@_spi(Syscall) import ISO_9945
internal import ISO_9945_C_Library
import Memory

extension Memory.Map {

    internal static func map(
        addr: Memory.Address? = nil,
        length: Memory.Address.Count,
        protection: Protection,
        fd: Int32 = -1,
        offset: ISO.`9945`.Kernel.File.Offset = .zero,
        flags: Options
    ) throws(Error) -> Memory.Address {
        guard let byteCount = Int(exactly: length), byteCount > 0 else {
            throw .invalid(.length)
        }

        let hint = unsafe addr.flatMap { unsafe UnsafeMutableRawPointer($0) }
        guard unsafe hint != nil || Int32(flags) & MAP_FIXED == 0 else {
            throw .map(.posix(EINVAL))
        }
        let result = unsafe mmap(
            hint,
            byteCount,
            Int32(protection),
            Int32(flags),
            fd,
            off_t(offset.underlying)
        )
        guard let mapped = unsafe result, unsafe mapped != MAP_FAILED else {
            throw .map(.captureErrno())
        }
        return unsafe Memory.Address(mapped)
    }

    public static func map(
        addr: Memory.Address? = nil,
        length: Memory.Address.Count,
        protection: Protection,
        descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        offset: ISO.`9945`.Kernel.File.Offset = .zero,
        flags: Options
    ) throws(Error) -> Memory.Address {
        try map(
            addr: addr,
            length: length,
            protection: protection,
            fd: descriptor._rawValue,
            offset: offset,
            flags: flags
        )
    }

    public static func unmap(
        addr: Memory.Address,
        length: Memory.Address.Count
    ) throws(Error) {
        guard let byteCount = Int(exactly: length), byteCount > 0 else {
            throw .invalid(.length)
        }
        guard unsafe munmap(UnsafeMutableRawPointer(addr), byteCount) == 0 else {
            throw .unmap(.captureErrno())
        }
    }

    public static func unmap(_ region: Region) throws(Error) {
        try unmap(addr: region.base, length: region.length)
    }

    public static func sync(
        addr: Memory.Address,
        length: Memory.Address.Count,
        flags: Sync.Options = .sync
    ) throws(Error) {
        guard let byteCount = Int(exactly: length), byteCount > 0 else {
            throw .invalid(.length)
        }
        guard unsafe msync(UnsafeMutableRawPointer(addr), byteCount, Int32(flags)) == 0 else {
            throw .sync(.captureErrno())
        }
    }

    public static func protect(
        addr: Memory.Address,
        length: Memory.Address.Count,
        protection: Protection
    ) throws(Error) {
        guard let byteCount = Int(exactly: length), byteCount > 0 else {
            throw .invalid(.length)
        }
        guard unsafe mprotect(UnsafeMutableRawPointer(addr), byteCount, Int32(protection)) == 0 else {
            throw .protect(.captureErrno())
        }
    }

    public static func advise(
        addr: Memory.Address,
        length: Memory.Address.Count,
        advice: Advice
    ) {

        guard let byteCount = Int(exactly: length) else {
            return
        }
        unsafe _ = madvise(UnsafeMutableRawPointer(addr), byteCount, Int32(advice))
    }
}
