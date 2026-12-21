#if File
    public import String
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.Attributes {

        public static func set(
            _ permissions: ISO.`9945`.Kernel.File.Permissions,
            at path: borrowing Path.Borrowed
        ) throws(Error) {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe _set(permissions, path: cString)
            }
        }

        @usableFromInline
        internal static func _set(
            _ permissions: ISO.`9945`.Kernel.File.Permissions,
            path: UnsafePointer<Path.Char>
        ) throws(Error) {
            let cPath = unsafe UnsafePointer<CChar>(path)
            let result = unsafe ISO_9945_C_Library::chmod(cPath, mode_t(UInt16(permissions)))

            guard result == 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Attributes {

        @_spi(Syscall)
        public static func set(
            _ permissions: ISO.`9945`.Kernel.File.Permissions,
            fd: Int32
        ) throws(Error) {
            let result = ISO_9945_C_Library::fchmod(fd, mode_t(UInt16(permissions)))

            guard result == 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Attributes {

        public static func set(
            _ permissions: ISO.`9945`.Kernel.File.Permissions,
            on descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            try set(permissions, fd: descriptor._rawValue)
        }
    }

    extension ISO.`9945`.Kernel.File.Attributes.Error {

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
