#if File
    public import String
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.Times {

        public static func set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            at path: borrowing Path.Borrowed,
            symbolicLink: ISO.`9945`.Kernel.Link.Symbolic.Following = .followed
        ) throws(Error) {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe _set(
                    access: accessTime,
                    modification: modificationTime,
                    path: cString,
                    followSymlinks: symbolicLink == .followed
                )
            }
        }

        @usableFromInline
        internal static func _set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            path: UnsafePointer<Path.Char>,
            followSymlinks: Bool = true
        ) throws(Error) {
            let times: [2 of timespec] = [try timespec(accessTime), try timespec(modificationTime)]

            let cPath = unsafe UnsafePointer<CChar>(path)
            let flags: Int32 = followSymlinks ? 0 : AT_SYMLINK_NOFOLLOW

            let result = times.span.withUnsafeBufferPointer { times in
                unsafe ISO_9945_C_Library::utimensat(AT_FDCWD, cPath, times.baseAddress, flags)
            }

            guard result == 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Times {

        @_spi(Syscall)
        public static func set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            fd: Int32
        ) throws(Error) {
            let times: [2 of timespec] = [try timespec(accessTime), try timespec(modificationTime)]

            let result = times.span.withUnsafeBufferPointer { times in
                unsafe ISO_9945_C_Library::futimens(fd, times.baseAddress)
            }

            guard result == 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Times {

        public static func set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            on descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            try set(
                access: accessTime,
                modification: modificationTime,
                fd: descriptor._rawValue
            )
        }
    }

    extension timespec {

        fileprivate init(_ instant: Time::Time.Instant) throws(ISO.`9945`.Kernel.File.Times.Error) {
            guard let seconds = time_t(exactly: instant.seconds) else { throw .unrepresentable }
            self.init(tv_sec: seconds, tv_nsec: Int(instant.nanoseconds))
        }
    }

    extension ISO.`9945`.Kernel.File.Times.Error {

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
