internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Group {

    public enum Effective {}
}

extension ISO.`9945`.Kernel.Group.Effective {

    public static func id() -> ISO.`9945`.Kernel.Group.ID {
        ISO.`9945`.Kernel.Group.ID(_unchecked: getegid())
    }

    public static func set(
        _ gid: ISO.`9945`.Kernel.Group.ID
    ) throws(Error::Error) {
        guard setegid(gid.underlying) == 0 else {
            throw Error::Error.current(operation: "setegid")
        }
    }
}
