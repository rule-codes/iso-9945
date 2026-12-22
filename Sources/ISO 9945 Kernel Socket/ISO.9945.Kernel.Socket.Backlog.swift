#if Socket
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Backlog {

        public static var max: ISO.`9945`.Kernel.Socket.Backlog {
            ISO.`9945`.Kernel.Socket.Backlog(ISO_9945_C_Library::SOMAXCONN)
        }
    }
#endif
