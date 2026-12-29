internal import ISO_9945_C_Library
import Memory

extension Memory.Lock {

    @unsafe
    public static func lock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Error) {
        try check(unsafe mlock(address, Int(bitPattern: length)), Error.lock)
    }

    @unsafe
    public static func unlock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Error) {
        try check(unsafe munlock(address, Int(bitPattern: length)), Error.unlock)
    }
}
