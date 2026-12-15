#if Socket
    @_spi(Syscall) public import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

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
            var err: Int32 = 0
            var len = socklen_t(MemoryLayout<Int32>.size)

            let rc = unsafe getsockopt(
                fd,
                SOL_SOCKET,
                SO_ERROR,
                &err,
                &len
            )

            guard rc == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }

            return .posix(err)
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
