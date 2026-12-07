#if File
    @_spi(Syscall) import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.File.System.Stats {

        /// The statistics of the file system that holds a path, by `statvfs`: its fragment size as the block size, its
        /// blocks, those free and those free to an unprivileged process, and its files. `statvfs` gives no kind and no
        /// type name, so the kind is 0 and the name nil.
        public static func get(path: borrowing Path.Borrowed) throws(Error) -> Self {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe get(unsafePath: UnsafePointer<CChar>(cString))
            }
        }

        internal static func get(unsafePath path: UnsafePointer<CChar>) throws(Error) -> Self {
            #if canImport(Darwin)
                var sb = Darwin.statvfs()
                guard unsafe (statvfs(path, &sb) == 0) else { throw Error(code: .posix(errno)) }
            #elseif canImport(Musl)
                var sb = Musl.statvfs()
                guard unsafe (statvfs(path, &sb) == 0) else { throw Error(code: .posix(errno)) }
            #elseif canImport(Glibc)
                var sb = Glibc.statvfs()
                guard unsafe (statvfs(path, &sb) == 0) else { throw Error(code: .posix(errno)) }
            #endif
            return Self(
                type: ISO.`9945`.Kernel.File.System.Kind(0),
                blockSize: ISO.`9945`.Kernel.File.System.Block.Size(UInt64(sb.f_frsize)),
                blocks: ISO.`9945`.Kernel.File.System.Block.Count(_unchecked: Cardinal(UInt(sb.f_blocks))),
                freeBlocks: ISO.`9945`.Kernel.File.System.Block.Count(_unchecked: Cardinal(UInt(sb.f_bfree))),
                availableBlocks: ISO.`9945`.Kernel.File.System.Block.Count(_unchecked: Cardinal(UInt(sb.f_bavail))),
                files: ISO.`9945`.Kernel.File.System.File.Count(_unchecked: Cardinal(UInt(sb.f_files))),
                freeFiles: ISO.`9945`.Kernel.File.System.File.Count(_unchecked: Cardinal(UInt(sb.f_ffree))),
                fsid: ISO.`9945`.Kernel.File.System.ID(_unchecked: UInt64(sb.f_fsid)),
                nameMax: ISO.`9945`.Kernel.File.System.Name.Length(_unchecked: Cardinal(UInt(sb.f_namemax)))
            )
        }
    }

    extension ISO.`9945`.Kernel.File.System.Stats {

        /// The bytes an unprivileged process may still write: the blocks free to it times the block size.
        public var available: UInt64 {
            UInt64(UInt(Int(bitPattern: availableBlocks.underlying))).multipliedReportingOverflow(by: blockSize.underlying).partialValue
        }
    }
#endif
