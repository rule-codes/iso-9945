#if File
    public import String
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.Delete {

        public static func delete(_ path: borrowing Path.Borrowed) throws(Error) {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe _delete(cString)
            }
        }

        @usableFromInline
        internal static func _delete(_ path: UnsafePointer<Path.Char>) throws(Error) {
            let cPath = unsafe UnsafePointer<CChar>(path)

            let result = unsafe ISO_9945_C_Library::unlink(cPath)

            try ISO.`9945`.Kernel.Syscall.require(result, .equals(0), orThrow: Error.current())
        }
    }

    extension ISO.`9945`.Kernel.File.Delete {

        @_spi(Syscall)
        public static func delete(
            fd: Int32,
            path: UnsafePointer<Path.Char>,
            flags: Int32 = 0
        ) throws(Error) {
            let cPath = unsafe UnsafePointer<CChar>(path)

            let result = unsafe ISO_9945_C_Library::unlinkat(fd, cPath, flags)

            try ISO.`9945`.Kernel.Syscall.require(result, .equals(0), orThrow: Error.current())
        }
    }

    extension ISO.`9945`.Kernel.File.Delete.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            switch code {
            case .ENOENT:
                return .notFound

            case .EACCES:
                return .permission

            case .EPERM:
                return .notPermitted

            case .EISDIR:
                return .isDirectory

            case .ENOTDIR:
                return .notDirectory

            case .EROFS:
                return .readOnly

            case .EBUSY:
                return .busy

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
