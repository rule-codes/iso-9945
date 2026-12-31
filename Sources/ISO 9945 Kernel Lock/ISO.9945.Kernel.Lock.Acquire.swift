#if Lock
    public import Clock

    extension ISO.`9945`.Kernel.Lock {

        public enum Acquire: Sendable, Equatable {

            case `try`

            case wait

            case deadline(Clock.Monotonic.Instant)
        }
    }

    extension ISO.`9945`.Kernel.Lock.Acquire: Swift.Hashable {}
#endif
