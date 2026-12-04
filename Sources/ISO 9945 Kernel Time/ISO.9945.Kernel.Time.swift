#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension Time::Time.Instant {

    public static func realtime() -> Time::Time.Instant {
        #if canImport(Darwin)
            var ts = Darwin.timespec()
        #elseif canImport(Musl)
            var ts = Musl.timespec()
        #elseif canImport(Glibc)
            var ts = Glibc.timespec()
        #endif
        unsafe clock_gettime(CLOCK_REALTIME, &ts)
        return Time::Time.Instant(
            _unchecked: (),
            secondsSinceUnixEpoch: Int64(ts.tv_sec),
            nanosecondFraction: Int32(ts.tv_nsec)
        )
    }
}
