internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Group {

    public enum Database {}
}

extension ISO.`9945`.Kernel.Group.Database {

    private static let maximumBufferSize = 1 << 20

    public static func find(name: String) throws(Error) -> Entry? {
        try unsafe withReentrantLookup { buffer, gr, result in
            name.withCString { cName in
                unsafe getgrnam_r(cName, gr, buffer.baseAddress, numericCast(buffer.count), result)
            }
        }
    }

    public static func find(gid: ISO.`9945`.Kernel.Group.ID) throws(Error) -> Entry? {
        try unsafe withReentrantLookup { buffer, gr, result in
            unsafe getgrgid_r(
                gid.underlying,
                gr,
                buffer.baseAddress,
                numericCast(buffer.count),
                result
            )
        }
    }

    private static func withReentrantLookup(
        _ lookup: (
            UnsafeMutableBufferPointer<CChar>,
            UnsafeMutablePointer<group>,
            UnsafeMutablePointer<UnsafeMutablePointer<group>?>
        ) -> Int32
    ) throws(Error) -> Entry? {
        var bufferSize = initialBufferSize()
        while true {
            var gr = unsafe group()
            var resultPtr: UnsafeMutablePointer<group>?

            let (rc, found) = Swift::withUnsafeTemporaryAllocation(of: CChar.self, capacity: bufferSize) {
                buffer -> (Int32, Entry?) in
                unsafe buffer.initialize(repeating: 0)
                let rc = withUnsafeMutablePointer(to: &gr) { grPtr in
                    withUnsafeMutablePointer(to: &resultPtr) { resultPtrPtr in
                        unsafe lookup(buffer, grPtr, resultPtrPtr)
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
        let suggested = sysconf(Int32(_SC_GETGR_R_SIZE_MAX))
        return suggested > 0 ? Int(suggested) : 1024
    }

    private static func entry(from gr: UnsafePointer<group>) -> Entry {
        var members: [String] = []
        if let memberList = unsafe gr.pointee.gr_mem {
            var i = 0
            while let member = unsafe memberList[i] {
                unsafe members.append(String(cString: member))
                i += 1
            }
        }

        return unsafe Entry(
            name: String(cString: gr.pointee.gr_name),
            gid: ISO.`9945`.Kernel.Group.ID(_unchecked: gr.pointee.gr_gid),
            members: members
        )
    }
}
