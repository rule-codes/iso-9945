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
            guard let accessSeconds = time_t(exactly: accessTime.seconds),
                let modificationSeconds = time_t(exactly: modificationTime.seconds)
            else {
                throw Error.unrepresentable
            }

            let cPath = unsafe UnsafePointer<CChar>(path)
            let flags: Int32 = followSymlinks ? 0 : AT_SYMLINK_NOFOLLOW

            let result = Swift::withUnsafeTemporaryAllocation(of: timespec.self, capacity: 2) { buffer -> Int32 in
                guard let times = buffer.baseAddress else {
                    preconditionFailure("A non-empty buffer has a base address")
                }
                var access = timespec()
                access.tv_sec = accessSeconds
                access.tv_nsec = Int(accessTime.nanoseconds)
                var modification = timespec()
                modification.tv_sec = modificationSeconds
                modification.tv_nsec = Int(modificationTime.nanoseconds)
                unsafe times.initialize(to: access)
                unsafe (times + 1).initialize(to: modification)
                return unsafe ISO_9945_C_Library::utimensat(AT_FDCWD, cPath, times, flags)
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
            guard let accessSeconds = time_t(exactly: accessTime.seconds),
                let modificationSeconds = time_t(exactly: modificationTime.seconds)
            else {
                throw Error.unrepresentable
            }

            let result = Swift::withUnsafeTemporaryAllocation(of: timespec.self, capacity: 2) { buffer -> Int32 in
                guard let times = buffer.baseAddress else {
                    preconditionFailure("A non-empty buffer has a base address")
                }
                var access = timespec()
                access.tv_sec = accessSeconds
                access.tv_nsec = Int(accessTime.nanoseconds)
                var modification = timespec()
                modification.tv_sec = modificationSeconds
                modification.tv_nsec = Int(modificationTime.nanoseconds)
                unsafe times.initialize(to: access)
                unsafe (times + 1).initialize(to: modification)
                return unsafe ISO_9945_C_Library::futimens(fd, times)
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
