#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Thread.Scheduling {

    public struct Policy: RawRepresentable, Sendable, Equatable, Hashable {

        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Scheduling.Policy {

    public static var fifo: Self { Self(rawValue: SCHED_FIFO) }

    public static var roundRobin: Self { Self(rawValue: SCHED_RR) }

    public static var other: Self { Self(rawValue: SCHED_OTHER) }
}

extension ISO.`9945`.Kernel.Thread.Scheduling.Policy {

    public var priorities: ClosedRange<Int32>? {
        let minimum = sched_get_priority_min(rawValue)
        let maximum = sched_get_priority_max(rawValue)
        guard minimum != -1, maximum != -1, minimum <= maximum else { return nil }
        return minimum...maximum
    }
}
