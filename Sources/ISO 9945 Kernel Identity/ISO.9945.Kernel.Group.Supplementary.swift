internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Group {

    public enum Supplementary {}
}

extension ISO.`9945`.Kernel.Group.Supplementary {

    public static func get() throws(Error::Error) -> [ISO.`9945`.Kernel.Group.ID] {
        try read(getgroups(0, nil))
    }

    internal static func read(_ count: Int32) throws(Error::Error) -> [ISO.`9945`.Kernel.Group.ID] {
        var failure: Error::Error?
        let groups = unsafe [ISO.`9945`.Kernel.Group.ID](unsafeUninitializedCapacity: max(Int(count), 0)) {
            buffer,
            initializedCount in
            let result = unsafe buffer.withMemoryRebound(to: gid_t.self) { gids in
                unsafe getgroups(count, gids.baseAddress)
            }
            guard result >= 0 else {
                failure = Error::Error.current(operation: "getgroups")
                return
            }
            initializedCount = min(Int(result), buffer.count)
        }
        if let failure {
            throw failure
        }
        return groups
    }
}
