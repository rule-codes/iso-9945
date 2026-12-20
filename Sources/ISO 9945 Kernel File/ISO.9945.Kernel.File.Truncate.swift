#if File
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File {

        public enum Truncate {}
    }

    extension ISO.`9945`.Kernel.File.Truncate {

        @_spi(Syscall)
        public static func truncate(
            fd: Int32,
            to length: ISO.`9945`.Kernel.File.Size
        ) throws(Error::Error) {
            let rc = ftruncate(fd, off_t(length.underlying))

            guard rc == 0 else {
                throw Error::Error.current(operation: "ftruncate")
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Truncate {

        public static func truncate(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            to length: ISO.`9945`.Kernel.File.Size
        ) throws(Error::Error) {
            try truncate(fd: descriptor._rawValue, to: length)
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public static func truncate(
            path: UnsafePointer<CChar>,
            to length: ISO.`9945`.Kernel.File.Size
        ) throws(Error::Error) {
            let rc = unsafe platformTruncate(path, off_t(length.underlying))

            guard rc == 0 else {
                throw Error::Error.current(operation: "truncate")
            }
        }
    }

    private func platformTruncate(_ path: UnsafePointer<CChar>, _ length: off_t) -> Int32 {
        unsafe ISO_9945_C_Library::truncate(path, length)
    }
#endif
