#if Directory
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Directory.Entry {

        init(record: UnsafePointer<dirent>) {
            guard let offset = MemoryLayout<dirent>.offset(of: \.d_name) else {
                preconditionFailure("dirent stores its name")
            }
            let bytes = unsafe UnsafeRawBufferPointer(
                start: record,
                count: Int(record.pointee.d_reclen)
            )
            var rawName = unsafe Swift::Array(bytes.dropFirst(offset).prefix { $0 != 0 })
            rawName.append(0)

            let type: ISO.`9945`.Kernel.File.Stats.Kind? =
                switch Int(unsafe record.pointee.d_type) {
                case Int(DT_REG): .regular
                case Int(DT_DIR): .directory
                case Int(DT_LNK): .link(.symbolic)
                case Int(DT_CHR): .device(.character)
                case Int(DT_BLK): .device(.block)
                case Int(DT_FIFO): .fifo
                case Int(DT_SOCK): .socket
                default: nil
                }

            self.init(
                rawName: rawName,
                inode: ISO.`9945`.Kernel.Inode(UInt64(unsafe record.pointee.d_ino)),
                type: type
            )
        }
    }
#endif
