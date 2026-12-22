internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Group {

    public enum Supplementary {}
}

extension ISO.`9945`.Kernel.Group.Supplementary {

    public static func get() throws(Error::Error) -> [ISO.`9945`.Kernel.Group.ID] {
        let count = getgroups(0, nil)
        guard count >= 0 else {
            throw Error::Error.current(operation: "getgroups")
        }

        var gids = [gid_t](repeating: 0, count: Int(count))
        let result = gids.withUnsafeMutableBufferPointer { buf in
            unsafe getgroups(count, buf.baseAddress)
        }

        guard result >= 0 else {
            throw Error::Error.current(operation: "getgroups")
        }

        return gids.prefix(Int(result)).map { ISO.`9945`.Kernel.Group.ID(_unchecked: $0) }
    }
}
