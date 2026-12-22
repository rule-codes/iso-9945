#if File
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.Control {

        @_spi(Syscall)
        public static func setNonBlocking(fd: Int32) throws(ISO.`9945`.Kernel.File.Control.Error) {
            let flags = ISO_9945_C_Library.fcntl(fd, F_GETFL)
            guard flags >= 0 else {
                throw Error.current()
            }
            let result = ISO_9945_C_Library.fcntl(fd, F_SETFL, flags | O_NONBLOCK)
            guard result >= 0 else {
                throw Error.current()
            }
        }

        @_spi(Syscall)
        public static func setBlocking(fd: Int32) throws(ISO.`9945`.Kernel.File.Control.Error) {
            let flags = ISO_9945_C_Library.fcntl(fd, F_GETFL)
            guard flags >= 0 else {
                throw Error.current()
            }
            let result = ISO_9945_C_Library.fcntl(fd, F_SETFL, flags & ~O_NONBLOCK)
            guard result >= 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Control {

        public static func setNonBlocking(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.File.Control.Error) {
            try setNonBlocking(fd: descriptor._rawValue)
        }

        public static func setBlocking(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.File.Control.Error) {
            try setBlocking(fd: descriptor._rawValue)
        }
    }

    extension ISO.`9945`.Kernel.File.Control.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            if let handleError = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                return .handle(handleError)
            }
            return .platform(Error::Error(code: code))
        }
    }
#endif
