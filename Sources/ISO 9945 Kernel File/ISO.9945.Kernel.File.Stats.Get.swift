#if File
    public import String
    @_spi(Syscall) import ISO_9945

    public import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.Stats {

        internal static func get(
            fd: Int32
        ) throws(ISO.`9945`.Kernel.File.Stats.Error) -> ISO.`9945`.Kernel.File.Stats {
            var sb = ISO_9945_C_Library::stat()
            guard unsafe (ISO_9945_C_Library::fstat(fd, &sb) == 0) else {
                throw Error(posixErrno: errno)
            }
            return try ISO.`9945`.Kernel.File.Stats(from: sb)
        }
    }

    extension ISO.`9945`.Kernel.File.Stats {

        public static func get(
            descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.File.Stats.Error) -> ISO.`9945`.Kernel.File.Stats {
            try get(fd: descriptor._rawValue)
        }

        public static func get(
            path: borrowing Path.Borrowed
        ) throws(Error) -> ISO.`9945`.Kernel.File.Stats {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe get(unsafePath: UnsafePointer<CChar>(cString))
            }
        }

        @unsafe
        public static func get(
            at path: UnsafePointer<Path.Char>
        ) throws(Error) -> ISO.`9945`.Kernel.File.Stats {
            try unsafe get(unsafePath: UnsafePointer<CChar>(path))
        }

        internal static func get(
            unsafePath path: UnsafePointer<CChar>
        ) throws(Error) -> ISO.`9945`.Kernel.File.Stats {
            var sb = ISO_9945_C_Library::stat()
            guard unsafe (ISO_9945_C_Library::stat(path, &sb) == 0) else {
                throw Error(posixErrno: errno)
            }
            return try ISO.`9945`.Kernel.File.Stats(from: sb)
        }

        public static func lget(
            path: borrowing Path.Borrowed
        ) throws(Error) -> ISO.`9945`.Kernel.File.Stats {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe lget(unsafePath: UnsafePointer<CChar>(cString))
            }
        }

        @unsafe
        public static func lget(
            at path: UnsafePointer<Path.Char>
        ) throws(Error) -> ISO.`9945`.Kernel.File.Stats {
            try unsafe lget(unsafePath: UnsafePointer<CChar>(path))
        }

        internal static func lget(
            unsafePath path: UnsafePointer<CChar>
        ) throws(Error) -> ISO.`9945`.Kernel.File.Stats {
            var sb = ISO_9945_C_Library::stat()
            guard unsafe (ISO_9945_C_Library::lstat(path, &sb) == 0) else {
                throw Error(posixErrno: errno)
            }
            return try ISO.`9945`.Kernel.File.Stats(from: sb)
        }
    }

    extension ISO.`9945`.Kernel.File.Stats.Error {
        @_spi(Syscall)
        public init(posixErrno code: Int32) {
            let errorCode = Error::Error.Code.posix(code)
            if let e = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: errorCode) {
                self = .handle(e)
                return
            }
            self = .platform(Error::Error(code: errorCode))
        }
    }

    extension Time::Time.Instant {

        internal init(status time: timespec) throws(ISO.`9945`.Kernel.File.Stats.Error) {
            do throws(Time::Time.Instant.Error) {
                try self.init(
                    secondsSinceUnixEpoch: Int64(time.tv_sec),
                    nanosecondFraction: Int32(clamping: time.tv_nsec)
                )
            } catch {
                throw .platform(Error::Error(code: .EOVERFLOW))
            }
        }
    }

    #if canImport(Darwin)
        extension ISO.`9945`.Kernel.File.Stats {

            // SOURCE: POSIX.1-2024, sys/stat.h, st_atim, st_mtim, st_ctim; Darwin spells them st_*timespec.
            internal init(from sb: Darwin.stat) throws(Error) {
                let atime = try Time::Time.Instant(status: sb.st_atimespec)
                let mtime = try Time::Time.Instant(status: sb.st_mtimespec)
                let ctime = try Time::Time.Instant(status: sb.st_ctimespec)

                self.init(
                    size: ISO.`9945`.Kernel.File.Size(Int64(sb.st_size)),
                    type: Kind(mode: sb.st_mode),
                    permissions: ISO.`9945`.Kernel.File.Permissions(
                        rawValue: UInt16(sb.st_mode & 0o7777)
                    ),
                    uid: ISO.`9945`.Kernel.User.ID(_unchecked: UInt32(sb.st_uid)),
                    gid: ISO.`9945`.Kernel.Group.ID(_unchecked: UInt32(sb.st_gid)),
                    inode: ISO.`9945`.Kernel.Inode(UInt64(sb.st_ino)),
                    device: ISO.`9945`.Kernel.Device(UInt64(UInt32(bitPattern: sb.st_dev))),
                    linkCount: ISO.`9945`.Kernel.Link.Count(_unchecked: Cardinal(UInt(sb.st_nlink))),
                    accessTime: atime,
                    modificationTime: mtime,
                    changeTime: ctime
                )
            }
        }
    #elseif canImport(Glibc)
        extension ISO.`9945`.Kernel.File.Stats {

            internal init(from sb: Glibc.stat) throws(Error) {
                let atime = try Time::Time.Instant(status: sb.st_atim)
                let mtime = try Time::Time.Instant(status: sb.st_mtim)
                let ctime = try Time::Time.Instant(status: sb.st_ctim)

                self.init(
                    size: ISO.`9945`.Kernel.File.Size(Int64(sb.st_size)),
                    type: Kind(mode: sb.st_mode),
                    permissions: ISO.`9945`.Kernel.File.Permissions(
                        rawValue: UInt16(sb.st_mode & 0o7777)
                    ),
                    uid: ISO.`9945`.Kernel.User.ID(_unchecked: UInt32(sb.st_uid)),
                    gid: ISO.`9945`.Kernel.Group.ID(_unchecked: UInt32(sb.st_gid)),
                    inode: ISO.`9945`.Kernel.Inode(UInt64(sb.st_ino)),
                    device: ISO.`9945`.Kernel.Device(UInt64(sb.st_dev)),
                    linkCount: ISO.`9945`.Kernel.Link.Count(_unchecked: Cardinal(UInt(sb.st_nlink))),
                    accessTime: atime,
                    modificationTime: mtime,
                    changeTime: ctime
                )
            }
        }
    #elseif canImport(Musl)
        extension ISO.`9945`.Kernel.File.Stats {

            internal init(from sb: Musl.stat) throws(Error) {
                let atime = try Time::Time.Instant(status: sb.st_atim)
                let mtime = try Time::Time.Instant(status: sb.st_mtim)
                let ctime = try Time::Time.Instant(status: sb.st_ctim)

                self.init(
                    size: ISO.`9945`.Kernel.File.Size(Int64(sb.st_size)),
                    type: Kind(mode: sb.st_mode),
                    permissions: ISO.`9945`.Kernel.File.Permissions(
                        rawValue: UInt16(sb.st_mode & 0o7777)
                    ),
                    uid: ISO.`9945`.Kernel.User.ID(_unchecked: UInt32(sb.st_uid)),
                    gid: ISO.`9945`.Kernel.Group.ID(_unchecked: UInt32(sb.st_gid)),
                    inode: ISO.`9945`.Kernel.Inode(UInt64(sb.st_ino)),
                    device: ISO.`9945`.Kernel.Device(UInt64(sb.st_dev)),
                    linkCount: ISO.`9945`.Kernel.Link.Count(_unchecked: Cardinal(UInt(sb.st_nlink))),
                    accessTime: atime,
                    modificationTime: mtime,
                    changeTime: ctime
                )
            }
        }
    #endif

    extension ISO.`9945`.Kernel.File.Stats.Kind {

        @_spi(Syscall)
        public init(mode: mode_t) {
            let fileType = mode & S_IFMT
            switch fileType {
            case S_IFREG:
                self = .regular

            case S_IFDIR:
                self = .directory

            case S_IFLNK:
                self = .link(.symbolic)

            case S_IFBLK:
                self = .device(.block)

            case S_IFCHR:
                self = .device(.character)

            case S_IFIFO:
                self = .fifo

            case S_IFSOCK:
                self = .socket

            default:
                self = .unknown
            }
        }
    }
#endif
