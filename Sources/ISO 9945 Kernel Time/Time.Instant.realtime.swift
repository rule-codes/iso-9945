internal import ISO_9945_C_Library

extension Time::Time.Instant {

    public static func realtime() -> Time::Time.Instant {
        var ts = ISO_9945_C_Library::timespec()
        unsafe clock_gettime(CLOCK_REALTIME, &ts)
        return Time::Time.Instant(
            _unchecked: (),
            secondsSinceUnixEpoch: Int64(ts.tv_sec),
            nanosecondFraction: Int32(truncatingIfNeeded: ts.tv_nsec)
        )
    }
}
