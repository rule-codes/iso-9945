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

        var failure: Error::Error?
        let groups = unsafe [ISO.`9945`.Kernel.Group.ID](unsafeUninitializedCapacity: Int(count)) { buffer, initializedCount in
            let result = unsafe buffer.withMemoryRebound(to: gid_t.self) { gids in
                unsafe getgroups(count, gids.baseAddress)
            }
            guard result >= 0 else {
                failure = Error::Error.current(operation: "getgroups")
                return
            }
            initializedCount = Swift::min(Int(result), buffer.count)
        }
        if let failure {
            throw failure
        }
        return groups
    }
}
