#if File
    public import String
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.Chown {

        public static func chown(
            path: borrowing Path.Borrowed,
            uid: ISO.`9945`.Kernel.User.ID,
            gid: ISO.`9945`.Kernel.Group.ID
        ) throws(Error) {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe _chown(path: cString, uid: uid, gid: gid)
            }
        }

        @usableFromInline
        internal static func _chown(
            path: UnsafePointer<Path.Char>,
            uid: ISO.`9945`.Kernel.User.ID,
            gid: ISO.`9945`.Kernel.Group.ID
        ) throws(Error) {
            let cPath = unsafe UnsafePointer<CChar>(path)
            let result = unsafe ISO_9945_C_Library::chown(cPath, uid.underlying, gid.underlying)

            guard result == 0 else {
                throw Error.current()
            }
        }

        public static func lchown(
            path: borrowing Path.Borrowed,
            uid: ISO.`9945`.Kernel.User.ID,
            gid: ISO.`9945`.Kernel.Group.ID
        ) throws(Error) {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe _lchown(path: cString, uid: uid, gid: gid)
            }
        }

        @usableFromInline
        internal static func _lchown(
            path: UnsafePointer<Path.Char>,
            uid: ISO.`9945`.Kernel.User.ID,
            gid: ISO.`9945`.Kernel.Group.ID
        ) throws(Error) {
            let cPath = unsafe UnsafePointer<CChar>(path)
            let result = unsafe ISO_9945_C_Library::lchown(cPath, uid.underlying, gid.underlying)

            guard result == 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Chown {

        @_spi(Syscall)
        public static func fchown(
            fd: Int32,
            uid: ISO.`9945`.Kernel.User.ID,
            gid: ISO.`9945`.Kernel.Group.ID
        ) throws(Error) {
            let result = ISO_9945_C_Library::fchown(fd, uid.underlying, gid.underlying)

            guard result == 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Chown {

        public static func fchown(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            uid: ISO.`9945`.Kernel.User.ID,
            gid: ISO.`9945`.Kernel.Group.ID
        ) throws(Error) {
            try fchown(fd: descriptor._rawValue, uid: uid, gid: gid)
        }
    }

    extension ISO.`9945`.Kernel.File.Chown.Error {

        @usableFromInline
        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            switch code {
            case .ENOENT:
                return .path(.notFound)

            case .ENAMETOOLONG:
                return .path(.tooLong)

            case .ELOOP:
                return .path(.loop)

            case .EACCES:
                return .permission(.forbidden)

            case .EPERM:
                return .permission(.notPermitted)

            case .EROFS:
                return .permission(.readOnlyFilesystem)

            case .EIO:
                return .io(.hardware)

            default:
                return .platform(Error::Error(code: code))
            }
        }
    }
#endif
