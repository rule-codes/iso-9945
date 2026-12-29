internal import ISO_9945_C_Library
public import String

extension ISO.`9945`.Glob {

    public enum Expand: Sendable {}
}

extension ISO.`9945`.Glob {

    public static func expand(
        pattern: borrowing Path.Borrowed,
        options: Expand.Options = []
    ) throws(Expand.Error) -> [Swift::String] {
        guard options.isSubset(of: .all) else { throw .unrecognized(code: Int32(options)) }

        var gt = unsafe glob_t()

        let result = unsafe glob(
            UnsafeRawPointer(pattern.pointer).assumingMemoryBound(to: CChar.self),
            Int32(options),
            nil,
            &gt
        )
        defer { unsafe globfree(&gt) }

        guard result == 0 else { throw .init(result) }
        let found = unsafe UnsafeBufferPointer(start: gt.gl_pathv, count: Int(clamping: gt.gl_pathc))
        var paths: [Swift::String] = []
        paths.reserveCapacity(found.count)

        for unsafe path in unsafe found {
            if let path = unsafe path { paths.append(unsafe Swift::String(cString: path)) }
        }
        return paths
    }
}
