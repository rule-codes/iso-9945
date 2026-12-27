#if Clock
    internal import ISO_9945_C_Library

    extension Clock.CPU.Process {

        public static func now() -> Instant {
            Instant(offset: .nanoseconds(timespec(CLOCK_PROCESS_CPUTIME_ID).nanoseconds))
        }
    }
#endif
