internal import ISO_9945_C_Library
import Memory

extension Memory.Map {

    @unsafe
    public static func advise(
        addr: UnsafeMutableRawPointer,
        length: Memory.Address.Count,
        advice: Memory.Map.Advice
    ) {

        _ = unsafe madvise(addr, Int(bitPattern: length), Int32(advice))
    }

    @unsafe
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
