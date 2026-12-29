internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.User {

    public enum Database {}
}

extension ISO.`9945`.Kernel.User.Database {

    public static func find(name: String) throws(Error) -> Entry? {
        try unsafe lookup { record, buffer, count, result in
            name.withCString { name in
                unsafe getpwnam_r(name, &record, buffer, count, &result)
            }
        }
    }

    public static func find(uid: ISO.`9945`.Kernel.User.ID) throws(Error) -> Entry? {
        try unsafe lookup { record, buffer, count, result in
            unsafe getpwuid_r(uid.underlying, &record, buffer, count, &result)
        }
    }

    internal static func lookup(
        _ call: (
            inout passwd,
            UnsafeMutablePointer<CChar>,
            Int,
            inout UnsafeMutablePointer<passwd>?
        ) -> Int32
    ) throws(Error) -> Entry? {
        do throws(Error::Error) {
            return try unsafe ISO.`9945`.Kernel.Reentrant.call(
                capacity: max(sysconf(Int32(truncatingIfNeeded: _SC_GETPW_R_SIZE_MAX)), 1024)
            ) { buffer, count in
                var record = unsafe passwd()
                var result: UnsafeMutablePointer<passwd>?
                let code = unsafe call(&record, buffer, count, &result)
                return unsafe (code, result == nil ? nil : Entry(record))
            }
        } catch {
            throw .lookup(error.code)
        }
    }
}

extension ISO.`9945`.Kernel.User.Database.Entry {

    internal init(_ record: passwd) {
        unsafe self.init(
            name: String(field: record.pw_name),
            uid: ISO.`9945`.Kernel.User.ID(_unchecked: record.pw_uid),
            gid: ISO.`9945`.Kernel.Group.ID(_unchecked: record.pw_gid),
            home: String(field: record.pw_dir),
            shell: String(field: record.pw_shell)
        )
    }
}
