#if Clock
    internal import ISO_9945_C_Library

    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux)
        extension Clock.CPU.Thread {

            public static func now() -> Instant {
                Instant(offset: .nanoseconds(timespec(CLOCK_THREAD_CPUTIME_ID).nanoseconds))
            }
        }
    #endif
#endif
