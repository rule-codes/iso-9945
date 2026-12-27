#if Clock
    internal import ISO_9945_C_Library

    extension Clock.Monotonic {

        public static var now: Instant {
            Instant(offset: .nanoseconds(timespec(CLOCK_MONOTONIC).nanoseconds))
        }
    }
#endif
