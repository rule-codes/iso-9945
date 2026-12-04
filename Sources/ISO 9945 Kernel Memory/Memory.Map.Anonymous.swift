import Memory

#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension Memory.Map.Anonymous {

    public static func map(
        length: Memory.Address.Count,
        protection: Memory.Map.Protection = [.read, .write],
        sharing: Memory.Map.Sharing = .private
    ) throws(Memory.Map.Error) -> Memory.Map.Region {
        let sharingFlag = sharing == .shared ? Memory.Map.Options.shared : Memory.Map.Options.private
        let flags = Memory.Map.Options(
            rawValue: Memory.Map.Options.anonymous.rawValue | sharingFlag.rawValue
        )

        let addr = try Memory.Map.map(
            length: length,
            protection: protection,
            flags: flags
        )

        return Memory.Map.Region(base: addr, length: length)
    }

    @available(*, deprecated, message: "rewrite: map(length: $0, protection: $1, sharing: $2 ? .shared : .private)")
    public static func map(
        length: Memory.Address.Count,
        protection: Memory.Map.Protection = [.read, .write],
        shared: Bool
    ) throws(Memory.Map.Error) -> Memory.Map.Region {
        try map(length: length, protection: protection, sharing: shared ? .shared : .private)
    }
}
