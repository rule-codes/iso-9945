#if Socket
    extension ISO.`9945`.Kernel.Socket.Option {

        /// The value of a socket option that is on or off: the `int` that `setsockopt` takes for it, 1 or 0.
        public enum Setting: Sendable, Equatable {

            /// The option is on; the value is 1.
            case enabled

            /// The option is off; the value is 0.
            case disabled
        }
    }
#endif
