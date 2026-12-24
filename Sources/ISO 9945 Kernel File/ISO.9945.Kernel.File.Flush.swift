#if File
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.Flush {

        @_spi(Syscall)
        public static func fsync(fd: Int32) throws(Error) {
            let result = ISO_9945_C_Library::fsync(fd)

            if result == 0 {
                return
            }

            throw Error.current()
        }

        #if canImport(Glibc) || canImport(Musl)

            // SOURCE: POSIX.1-2024, fdatasync; Darwin's C library does not declare it.
            @_spi(Syscall)
            public static func fdatasync(fd: Int32) throws(Error) {
                let result = ISO_9945_C_Library::fdatasync(fd)

                if result == 0 {
                    return
                }

                throw Error.current()
            }
        #endif
    }

    extension ISO.`9945`.Kernel.File.Flush {

        public static func fsync(_ descriptor: borrowing ISO.`9945`.Kernel.Descriptor) throws(Error) {
            try fsync(fd: descriptor._rawValue)
        }

        #if canImport(Glibc) || canImport(Musl)

            // SOURCE: POSIX.1-2024, fdatasync; Darwin's C library does not declare it.
            public static func fdatasync(
                _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
            ) throws(Error) {
                try fdatasync(fd: descriptor._rawValue)
            }
        #endif
    }

    extension ISO.`9945`.Kernel.File.Flush.Error {

        @_spi(Syscall)
        public static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            if let handleError = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                return .handle(handleError)
            }
            return .platform(Error::Error(code: code))
        }
    }
#endif
