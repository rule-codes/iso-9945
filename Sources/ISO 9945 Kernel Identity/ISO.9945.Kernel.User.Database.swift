internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.User {

    public enum Database {}
}

extension ISO.`9945`.Kernel.User.Database {

    private static let maximumBufferSize = 1 << 20

    public static func find(name: String) throws(Error) -> Entry? {
        try unsafe withReentrantLookup { buffer, pwd, result in
            guard let base = buffer.baseAddress else {
                preconditionFailure("lookup buffer is non-empty")
            }
            return name.withCString { cName in
                unsafe getpwnam_r(
                    cName,
                    pwd,
                    base,
                    numericCast(buffer.count),
                    result
                )
            }
        }
    }

    public static func find(uid: ISO.`9945`.Kernel.User.ID) throws(Error) -> Entry? {
        try unsafe withReentrantLookup { buffer, pwd, result in
            guard let base = buffer.baseAddress else {
                preconditionFailure("lookup buffer is non-empty")
            }
            return unsafe getpwuid_r(
                uid.underlying,
                pwd,
                base,
                numericCast(buffer.count),
                result
            )
        }
    }

    private static func withReentrantLookup(
        _ lookup: (
            UnsafeMutableBufferPointer<CChar>,
            UnsafeMutablePointer<passwd>,
            UnsafeMutablePointer<UnsafeMutablePointer<passwd>?>
        ) -> Int32
    ) throws(Error) -> Entry? {
        var bufferSize = initialBufferSize()
        while true {
            var pwd = unsafe passwd()
            var resultPtr: UnsafeMutablePointer<passwd>?

            let (rc, found) = Swift::withUnsafeTemporaryAllocation(of: CChar.self, capacity: bufferSize) {
                buffer -> (Int32, Entry?) in
                unsafe buffer.initialize(repeating: 0)
                let rc = withUnsafeMutablePointer(to: &pwd) { pwdPtr in
                    withUnsafeMutablePointer(to: &resultPtr) { resultPtrPtr in
                        unsafe lookup(buffer, pwdPtr, resultPtrPtr)
                    }
                }
                guard rc == 0, let resultPtr = unsafe resultPtr else { return (rc, nil) }
                return (rc, unsafe entry(from: resultPtr))
            }

            if rc == 0 { return found }

            if rc == ERANGE, bufferSize < maximumBufferSize {
                bufferSize *= 2
                continue
            }

            throw .lookup(.posix(rc))
        }
    }

    private static func initialBufferSize() -> Int {
        let suggested = sysconf(Int32(_SC_GETPW_R_SIZE_MAX))
        return suggested > 0 ? Int(suggested) : 1024
    }

    private static func entry(from pw: UnsafePointer<passwd>) -> Entry {
        unsafe Entry(
            name: String(cString: pw.pointee.pw_name),
            uid: ISO.`9945`.Kernel.User.ID(_unchecked: pw.pointee.pw_uid),
            gid: ISO.`9945`.Kernel.Group.ID(_unchecked: pw.pointee.pw_gid),
            home: String(cString: pw.pointee.pw_dir),
            shell: String(cString: pw.pointee.pw_shell)
        )
    }
}
