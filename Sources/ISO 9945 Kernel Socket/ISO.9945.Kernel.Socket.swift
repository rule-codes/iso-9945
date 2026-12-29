#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket {

        public static func getError(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Error::Error.Code {
            try getError(fd: descriptor._rawValue)
        }
    }

    extension ISO.`9945`.Kernel.Socket {

        internal static func getError(
            fd: Int32
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> Error::Error.Code {
            .posix(try Option.get(fd: fd, level: .socket, name: SO_ERROR))
        }
    }

    extension ISO.`9945`.Kernel.Socket {

        internal static func seal(
            _ descriptor: consuming ISO.`9945`.Kernel.Descriptor
        ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.Descriptor {
            guard fcntl(descriptor._rawValue, F_SETFD, FD_CLOEXEC) == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }
            return descriptor
        }
    }

    extension ISO.`9945`.Kernel.Socket.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            return .platform(Error::Error(code: code))
        }
    }
#endif
