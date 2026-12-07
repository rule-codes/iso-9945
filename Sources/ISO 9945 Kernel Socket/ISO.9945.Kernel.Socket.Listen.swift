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
            "ISO.9945.Kernel.Socket.Listen: unsupported platform (no Darwin, Glibc, Musl, or Android)"
        )
    #endif

    extension ISO.`9945`.Kernel.Socket {

        public enum Listen {}
    }

    extension ISO.`9945`.Kernel.Socket.Listen {

        public static func listen(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            backlog: ISO.`9945`.Kernel.Socket.Backlog = .max
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            try listen(fd: descriptor._rawValue, backlog: backlog)
        }
    }

    extension ISO.`9945`.Kernel.Socket.Listen {

        internal static func listen(
            fd: Int32,
            backlog: ISO.`9945`.Kernel.Socket.Backlog = .max
        ) throws(ISO.`9945`.Kernel.Socket.Error) {
            let rc = platformListen(fd, Int32(backlog))

            guard rc == 0 else {
                throw ISO.`9945`.Kernel.Socket.Error.current()
            }
        }
    }

    private func platformListen(_ fd: Int32, _ backlog: Int32) -> Int32 {
        #if canImport(Darwin)
            Darwin.listen(fd, backlog)
        #elseif canImport(Glibc)
            Glibc.listen(fd, backlog)
        #elseif canImport(Musl)
            Musl.listen(fd, backlog)
        #elseif canImport(Android)
            unsafe Android.listen(fd, backlog)
        #else
            #error(
                "ISO.9945.Kernel.Socket.Listen: unsupported platform (no Darwin, Glibc, Musl, or Android)"
            )
        #endif
    }
#endif
