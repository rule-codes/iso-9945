#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Shutdown {

        public static func shutdown(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            how: How
        ) throws(Error) {
            try shutdown(fd: descriptor._rawValue, how: how)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Shutdown {

        internal static func shutdown(
            fd: Int32,
            how: How
        ) throws(Error) {
            let result = ISO_9945_C_Library.shutdown(fd, how.rawValue)

            guard result == 0 else {
                throw ISO.`9945`.Kernel.Socket.Shutdown.Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Shutdown.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            return .platform(Error::Error(code: code))
        }
    }
#endif
