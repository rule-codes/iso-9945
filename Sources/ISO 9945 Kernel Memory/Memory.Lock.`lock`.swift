internal import ISO_9945_C_Library
import Memory

extension Memory.Lock {

    @unsafe
    public static func lock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Error) {
        guard unsafe (mlock(address, Int(bitPattern: length)) == 0) else {
            throw .lock(.captureErrno())
        }
    }

    @unsafe
    public static func unlock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Error) {
        guard unsafe (munlock(address, Int(bitPattern: length)) == 0) else {
            throw .unlock(.captureErrno())
        }
    }
}
