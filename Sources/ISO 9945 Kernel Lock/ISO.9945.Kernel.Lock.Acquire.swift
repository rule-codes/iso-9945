#if Lock
    public import Clock

    extension ISO.`9945`.Kernel.Lock {

        public enum Acquire: Sendable, Equatable {

            case `try`

            case wait

            case deadline(Clock.Continuous.Instant)
        }
    }
#endif
