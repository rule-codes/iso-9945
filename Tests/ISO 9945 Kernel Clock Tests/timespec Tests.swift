#if Clock
    import ISO_9945_C_Library
    import Testing

    @testable import ISO_9945_Kernel_Clock

    @Suite
    struct `timespec Tests` {
        @Test(arguments: [
            (0, 0, 0),
            (0, 1, 1),
            (1, 999_999_999, 1_999_999_999),
            (18_446_744_073, 709_551_615, UInt64.max),
        ])
        func `a reading is its seconds and nanoseconds together`(seconds: Int, nanoseconds: Int, total: UInt64) {
            var reading = timespec()
            reading.tv_sec = seconds
            reading.tv_nsec = nanoseconds
            #expect(reading.nanoseconds == total)
        }
    }
#endif
