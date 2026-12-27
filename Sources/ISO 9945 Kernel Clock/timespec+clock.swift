#if Clock
    internal import ISO_9945_C_Library

    extension timespec {

        init(_ clock: clockid_t) {
            self.init()
            unsafe clock_gettime(clock, &self)
        }

        var nanoseconds: UInt64 {
            UInt64(truncatingIfNeeded: tv_sec) &* 1_000_000_000 &+ UInt64(truncatingIfNeeded: tv_nsec)
        }
    }
#endif
