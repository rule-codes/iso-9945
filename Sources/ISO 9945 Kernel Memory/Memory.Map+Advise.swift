import Memory

#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension Memory.Map {

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func advise(
        addr: UnsafeMutableRawPointer,
        length: Memory.Address.Count,
        advice: Memory.Map.Advice
    ) {

        _ = unsafe madvise(addr, Int(bitPattern: length), Int32(advice))
    }

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func advise(
        addr: UnsafeRawPointer,
        length: Memory.Address.Count,
        advice: Memory.Map.Advice
    ) {
        _ = unsafe madvise(
            UnsafeMutableRawPointer(mutating: addr),
            Int(bitPattern: length),
            Int32(advice)
        )
    }
}
