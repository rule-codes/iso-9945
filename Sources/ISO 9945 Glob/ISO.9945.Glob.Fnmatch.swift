internal import ISO_9945_C_Library
internal import ISO_9945_Shims
public import String

extension ISO.`9945`.Glob {

    public enum Fnmatch: Sendable {}
}

extension ISO.`9945`.Glob {

    public static func fnmatch(
        pattern: borrowing Path.Borrowed,
        name: borrowing Path.Borrowed,
        options: Fnmatch.Options = []
    ) throws(Fnmatch.Error) -> Bool {
        let result = unsafe iso9945_fnmatch(
            UnsafeRawPointer(pattern.pointer).assumingMemoryBound(to: CChar.self),
            UnsafeRawPointer(name.pointer).assumingMemoryBound(to: CChar.self),
            Int32(options)
        )
        return try Fnmatch.isMatch(result)
    }
}

extension ISO.`9945`.Glob.Fnmatch {

    static func isMatch(_ result: Int32) throws(Error) -> Bool {
        switch result {
        case 0: return true
        case FNM_NOMATCH: return false
        default: throw .failed(code: result)
        }
    }
}
