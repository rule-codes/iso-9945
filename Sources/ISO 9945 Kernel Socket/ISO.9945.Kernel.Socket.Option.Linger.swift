#if Socket

    extension ISO.`9945`.Kernel.Socket.Option {

        public enum Linger: Sendable, Equatable {

            case disabled

            case enabled(Duration)
        }
    }
#endif
