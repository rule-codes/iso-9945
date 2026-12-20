#if Socket
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Options {

        public static let nonBlock = Self(rawValue: Int32(O_NONBLOCK))

        public static let closeOnExec = Self(rawValue: Int32(O_CLOEXEC))

        public static let asyncDefault: Self = [.nonBlock, .closeOnExec]
    }
#endif
