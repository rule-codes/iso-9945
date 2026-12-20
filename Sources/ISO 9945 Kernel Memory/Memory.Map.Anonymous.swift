internal import ISO_9945_C_Library
import Memory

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
}
