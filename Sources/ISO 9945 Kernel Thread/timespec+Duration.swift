internal import ISO_9945_C_Library

extension timespec {

    static let longest = Swift.Duration.seconds(1 << 33 as Int64)

    init(_ duration: Swift.Duration) {
        let (seconds, attoseconds) = min(max(duration, .zero), Self.longest).components
        self.init()
        self.tv_sec = Int(clamping: seconds)
        self.tv_nsec = Int(truncatingIfNeeded: attoseconds / 1_000_000_000)
    }

    var nanoseconds: Int64 {
        Int64(truncatingIfNeeded: tv_sec) &* 1_000_000_000 &+ Int64(truncatingIfNeeded: tv_nsec)
    }

    mutating func advance(by interval: timespec) {
        let nanoseconds = (tv_nsec &+ interval.tv_nsec).quotientAndRemainder(dividingBy: 1_000_000_000)
        let (whole, isPast) = tv_sec.addingReportingOverflow(interval.tv_sec)
        let (total, isPastByCarry) = whole.addingReportingOverflow(nanoseconds.quotient)
        tv_sec = isPast || isPastByCarry ? .max : total
        tv_nsec = nanoseconds.remainder
    }
}
