internal import ISO_9945_Shims
public import String

extension ISO.`9945`.Glob {

    @frozen public enum Fnmatch: Sendable {}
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
        if result == 0 { return true }
        if result == iso9945_fnm_nomatch() { return false }
        throw ISO.`9945`.Glob.Fnmatch.Error.failed(code: result)
    }
}
