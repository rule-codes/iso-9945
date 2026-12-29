internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Group {

    public enum Database {}
}

extension ISO.`9945`.Kernel.Group.Database {

    public static func find(name: String) throws(Error) -> Entry? {
        try unsafe lookup { record, buffer, count, result in
            name.withCString { name in
                unsafe getgrnam_r(name, &record, buffer, count, &result)
            }
        }
    }

    public static func find(gid: ISO.`9945`.Kernel.Group.ID) throws(Error) -> Entry? {
        try unsafe lookup { record, buffer, count, result in
            unsafe getgrgid_r(gid.underlying, &record, buffer, count, &result)
        }
    }

    internal static func lookup(
        _ call: (
            inout group,
            UnsafeMutablePointer<CChar>,
            Int,
            inout UnsafeMutablePointer<group>?
        ) -> Int32
    ) throws(Error) -> Entry? {
        do throws(Error::Error) {
            return try unsafe ISO.`9945`.Kernel.Reentrant.call(
                capacity: max(sysconf(Int32(truncatingIfNeeded: _SC_GETGR_R_SIZE_MAX)), 1024)
            ) { buffer, count in
                var record = unsafe group()
                var result: UnsafeMutablePointer<group>?
                let code = unsafe call(&record, buffer, count, &result)
                return unsafe (code, result == nil ? nil : Entry(record))
            }
        } catch {
            throw .lookup(error.code)
        }
    }
}

extension ISO.`9945`.Kernel.Group.Database.Entry {

    internal init(_ record: group) {
        var members: [String] = []
        if var next = unsafe record.gr_mem {
            while let member = unsafe next.pointee {
                unsafe members.append(String(cString: member))
                unsafe next = next.successor()
            }
        }
        unsafe self.init(
            name: String(field: record.gr_name),
            gid: ISO.`9945`.Kernel.Group.ID(_unchecked: record.gr_gid),
            members: members
        )
    }
}
