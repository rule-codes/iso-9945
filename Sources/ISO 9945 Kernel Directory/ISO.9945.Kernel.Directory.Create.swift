#if Directory
    @_spi(Syscall) import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.Directory.Create {

        public static func create(
            _ path: borrowing Path.Borrowed,
            permissions: ISO.`9945`.Kernel.File.Permissions = ISO.`9945`.Kernel.File.Permissions(
                rawValue: 0o755
            )
        ) throws(Error) {
            try unsafe path.withUnsafePointer { (ptr: UnsafePointer<Path.Char>) throws(Error) in
                try unsafe _create(ptr, permissions: permissions)
            }
        }

        @usableFromInline
        internal static func _create(
            _ path: UnsafePointer<Path.Char>,
            permissions: ISO.`9945`.Kernel.File.Permissions = ISO.`9945`.Kernel.File.Permissions(
                rawValue: 0o755
            )
        ) throws(Error) {
            let cPath = unsafe UnsafePointer<CChar>(path)

            #if canImport(Darwin)
                let result = unsafe Darwin.mkdir(cPath, mode_t(permissions.rawValue))
            #elseif canImport(Musl)
                let result = unsafe Musl.mkdir(cPath, mode_t(permissions.rawValue))
            #elseif canImport(Glibc)
                let result = unsafe Glibc.mkdir(cPath, mode_t(permissions.rawValue))
            #endif

            guard result == 0 else {
                throw Error.current()
            }
        }

        @_spi(Syscall)
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public static func mkdirat(
            descriptor: Int32,
            path: UnsafePointer<Path.Char>,
            permissions: ISO.`9945`.Kernel.File.Permissions = ISO.`9945`.Kernel.File.Permissions(
                rawValue: 0o755
            )
        ) -> Int32 {
            let cPath = unsafe UnsafePointer<CChar>(path)

            #if canImport(Darwin)
                return unsafe Darwin.mkdirat(descriptor, cPath, mode_t(permissions.rawValue))
            #elseif canImport(Musl)
                return unsafe Musl.mkdirat(descriptor, cPath, mode_t(permissions.rawValue))
            #elseif canImport(Glibc)
                return unsafe Glibc.mkdirat(descriptor, cPath, mode_t(permissions.rawValue))
            #else
                #error(
                    "ISO.9945.Kernel.Directory.Create.mkdirat: unsupported platform (no Darwin, Glibc, or Musl)"
                )
            #endif
        }

        public static func create(
            _ path: borrowing Path.Borrowed,
            relativeTo descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            permissions: ISO.`9945`.Kernel.File.Permissions = ISO.`9945`.Kernel.File.Permissions(
                rawValue: 0o755
            )
        ) throws(Error) {
            let raw = descriptor._rawValue
            try unsafe path.withUnsafePointer { (ptr: UnsafePointer<Path.Char>) throws(Error) in
                let result = unsafe Self.mkdirat(descriptor: raw, path: ptr, permissions: permissions)
                guard result == 0 else {
                    throw Error.current()
                }
            }
        }
    }

    extension ISO.`9945`.Kernel.Directory.Create.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            switch code {
            case .ENOENT:
                return .notFound

            case .EACCES, .EPERM:
                return .permission

            case .EEXIST:
                return .exists

            case .ENOTDIR:
                return .notDirectory

            case .EROFS:
                return .readOnly

            case .ENOSPC:
                return .noSpace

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
