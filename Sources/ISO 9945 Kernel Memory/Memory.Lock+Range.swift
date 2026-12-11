import Memory

#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension Memory.Lock {

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func lock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Error) {
        guard unsafe (mlock(address, Int(bitPattern: length)) == 0) else {
            throw .lock(.captureErrno())
        }
    }

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func unlock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Error) {
        guard unsafe (munlock(address, Int(bitPattern: length)) == 0) else {
            throw .unlock(.captureErrno())
        }
    }
}
