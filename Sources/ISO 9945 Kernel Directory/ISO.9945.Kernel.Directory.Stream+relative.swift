#if Directory
    public import String
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    // SOURCE: POSIX.1-2024, openat, fdopendir, fstatat, unlinkat.
    extension ISO.`9945`.Kernel.Directory.Stream {

        public static func unfollowed(
            at path: borrowing Path.Borrowed
        ) throws(ISO.`9945`.Kernel.Directory.Error) -> ISO.`9945`.Kernel.Directory.Stream {
            try unsafe path.withUnsafePointer { (pointer: UnsafePointer<Path.Char>) throws(ISO.`9945`.Kernel.Directory.Error) in
                try adopt(
                    unsafe ISO_9945_C_Library.open(UnsafePointer<CChar>(pointer), O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
                )
            }
        }

        public func open(
            _ entry: borrowing ISO.`9945`.Kernel.Directory.Entry
        ) throws(ISO.`9945`.Kernel.Directory.Error) -> ISO.`9945`.Kernel.Directory.Stream {
            let parent = try descriptor()
            return try entry.withName { name throws(ISO.`9945`.Kernel.Directory.Error) in
                try unsafe name.withUnsafePointer { (pointer: UnsafePointer<Path.Char>) throws(ISO.`9945`.Kernel.Directory.Error) in
                    try Self.adopt(
                        unsafe openat(parent, UnsafePointer<CChar>(pointer), O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
                    )
                }
            }
        }

        public func isDirectory(
            _ entry: borrowing ISO.`9945`.Kernel.Directory.Entry
        ) throws(ISO.`9945`.Kernel.Directory.Remove.Error) -> Bool {
            let parent = unsafe dir.map { unsafe dirfd($0) } ?? -1
            var status = ISO_9945_C_Library::stat()
            let result = entry.withName { name in
                unsafe name.withUnsafePointer { (pointer: UnsafePointer<Path.Char>) in
                    unsafe fstatat(parent, UnsafePointer<CChar>(pointer), &status, AT_SYMLINK_NOFOLLOW)
                }
            }
            guard result == 0 else { throw .current() }
            return status.st_mode & S_IFMT == S_IFDIR
        }

        public func remove(
            _ entry: borrowing ISO.`9945`.Kernel.Directory.Entry
        ) throws(ISO.`9945`.Kernel.Directory.Remove.Error) {
            try unlink(entry, flags: 0)
        }

        public func removeDirectory(
            _ entry: borrowing ISO.`9945`.Kernel.Directory.Entry
        ) throws(ISO.`9945`.Kernel.Directory.Remove.Error) {
            try unlink(entry, flags: AT_REMOVEDIR)
        }

        private func unlink(
            _ entry: borrowing ISO.`9945`.Kernel.Directory.Entry,
            flags: Int32
        ) throws(ISO.`9945`.Kernel.Directory.Remove.Error) {
            let parent = unsafe dir.map { unsafe dirfd($0) } ?? -1
            let result = entry.withName { name in
                unsafe name.withUnsafePointer { (pointer: UnsafePointer<Path.Char>) in
                    unsafe unlinkat(parent, UnsafePointer<CChar>(pointer), flags)
                }
            }
            guard result == 0 else { throw .current() }
        }

        private func descriptor() throws(ISO.`9945`.Kernel.Directory.Error) -> Int32 {
            guard let dir = unsafe dir else { throw .closed }
            return unsafe dirfd(dir)
        }

        private static func adopt(
            _ descriptor: Int32
        ) throws(ISO.`9945`.Kernel.Directory.Error) -> ISO.`9945`.Kernel.Directory.Stream {
            guard descriptor >= 0 else {
                if errno == ELOOP { throw .notDirectory }
                throw .currentOpen()
            }
            guard let dir = unsafe fdopendir(descriptor) else {
                let error = ISO.`9945`.Kernel.Directory.Error.currentOpen()
                _ = ISO_9945_C_Library.close(descriptor)
                throw error
            }
            return unsafe ISO.`9945`.Kernel.Directory.Stream(dir: dir)
        }
    }
#endif
