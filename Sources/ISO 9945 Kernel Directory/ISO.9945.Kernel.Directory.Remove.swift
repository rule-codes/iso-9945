#if Directory
    public import String
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Directory.Remove {

        public static func remove(_ path: borrowing Path.Borrowed) throws(Error) {
            try unsafe path.withUnsafePointer { (ptr: UnsafePointer<Path.Char>) throws(Error) in
                try unsafe _remove(ptr)
            }
        }

        @usableFromInline
        @unsafe
        internal static func _remove(_ path: UnsafePointer<Path.Char>) throws(Error) {
            let cPath = unsafe UnsafePointer<CChar>(path)

            let result = unsafe ISO_9945_C_Library::rmdir(cPath)

            guard result == 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.Directory.Remove.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            switch code {
            case .ENOENT:
                return .notFound

            case .EACCES:
                return .permission

            case .EPERM:
                return .notPermitted

            case .ENOTEMPTY:
                return .notEmpty

            case .ENOTDIR:
                return .notDirectory

            case .EBUSY:
                return .busy

            case .EROFS:
                return .readOnly

            case .ELOOP:
                return .loop

            case .ENAMETOOLONG:
                return .nameTooLong

            default:
                return .platform(Error::Error(code: code))
            }
        }
    }
#endif
