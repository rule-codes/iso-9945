#if Socket
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Message.Options {

        public static let outOfBand = Self(rawValue: Int32(truncatingIfNeeded: MSG_OOB))

        public static let peek = Self(rawValue: Int32(truncatingIfNeeded: MSG_PEEK))

        public static let waitAll = Self(rawValue: Int32(truncatingIfNeeded: MSG_WAITALL))

        public static let endOfRecord = Self(rawValue: Int32(truncatingIfNeeded: MSG_EOR))

        public static let dontRoute = Self(rawValue: Int32(truncatingIfNeeded: MSG_DONTROUTE))

        public static let truncate = Self(rawValue: Int32(truncatingIfNeeded: MSG_TRUNC))

        public static let controlTruncate = Self(rawValue: Int32(truncatingIfNeeded: MSG_CTRUNC))

        public static let dontWait = Self(rawValue: Int32(truncatingIfNeeded: MSG_DONTWAIT))

        #if canImport(Glibc) || canImport(Musl) || canImport(Android)
            // SOURCE: POSIX.1-2024, send, MSG_NOSIGNAL; Darwin's C library does not define it.
            public static let noSignal = Self(rawValue: Int32(truncatingIfNeeded: MSG_NOSIGNAL))
        #endif
    }
#endif
