internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.User {

    public enum Effective {}
}

extension ISO.`9945`.Kernel.User.Effective {

    public static func id() -> ISO.`9945`.Kernel.User.ID {
        ISO.`9945`.Kernel.User.ID(_unchecked: geteuid())
    }

    public static func set(
        _ uid: ISO.`9945`.Kernel.User.ID
    ) throws(Error::Error) {
        guard seteuid(uid.underlying) == 0 else {
            throw Error::Error.current(operation: "seteuid")
        }
    }
}
