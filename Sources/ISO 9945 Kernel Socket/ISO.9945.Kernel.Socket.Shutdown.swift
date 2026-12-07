#if Socket
    @_spi(Syscall) public import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #elseif canImport(Android)
        internal import Android
    #else
        #error(
            "ISO.9945.Kernel.Socket.Shutdown: unsupported platform (no Darwin, Glibc, Musl, or Android)"
        )
    #endif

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
            #if canImport(Darwin)
                let result = Darwin.shutdown(fd, how.rawValue)
            #elseif canImport(Musl)
                let result = Musl.shutdown(fd, how.rawValue)
            #elseif canImport(Glibc)
                let result = Glibc.shutdown(fd, how.rawValue)
            #elseif canImport(Android)
                let result = Android.shutdown(fd, how.rawValue)
            #else
                #error(
                    "ISO.9945.Kernel.Socket.Shutdown.shutdown: unsupported platform (no Darwin, Glibc, Musl, or Android)"
                )
            #endif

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
