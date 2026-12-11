#if Socket
    extension ISO.`9945`.Kernel.Socket.Option {

        public enum Setting: Sendable, Equatable {

            case enabled

            case disabled
        }
    }
#endif
