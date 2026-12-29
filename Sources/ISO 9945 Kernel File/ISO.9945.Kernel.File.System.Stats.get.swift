#if File
    public import String
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.System.Stats {

        public static func get(path: borrowing Path.Borrowed) throws(Error) -> Self {
            try unsafe path.withUnsafePointer { cString throws(Error) in
                try unsafe get(unsafePath: UnsafePointer<CChar>(cString))
            }
        }

        internal static func get(unsafePath path: UnsafePointer<CChar>) throws(Error) -> Self {
            var sb = ISO_9945_C_Library::statvfs()
            guard unsafe (statvfs(path, &sb) == 0) else { throw Error(code: .posix(errno)) }
            return Self(
                options: ISO.`9945`.Kernel.File.System.Options(rawValue: UInt64(sb.f_flag)),
                type: nil,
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

        public var available: UInt64 {
            get throws(Error) {
                let blocks = UInt64(UInt(bitPattern: Int(bitPattern: availableBlocks.underlying)))
                let bytes = blocks.multipliedReportingOverflow(by: blockSize.underlying)
                guard !bytes.overflow else { throw .platform(Error::Error(code: .EOVERFLOW)) }
                return bytes.partialValue
            }
        }
    }
#endif
