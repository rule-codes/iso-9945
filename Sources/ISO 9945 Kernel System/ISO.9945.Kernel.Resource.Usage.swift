public import Cardinal
public import Error
internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Resource {

    public struct Usage: Sendable, Hashable {

        public var user: Duration

        public var system: Duration

        public var peak: Cardinal

        public var faults: Faults

        public var switches: Switches

        public init(user: Duration, system: Duration, peak: Cardinal, faults: Faults, switches: Switches) {
            self.user = user
            self.system = system
            self.peak = peak
            self.faults = faults
            self.switches = switches
        }
    }
}

extension ISO.`9945`.Kernel.Resource.Usage {

    public static func get(_ scope: Scope) throws(Error::Error) -> Self {
        var usage = rusage()
        guard unsafe Self.getrusage(scope, &usage) == 0 else {
            throw Error::Error(code: .posix(errno))
        }
        return Self(
            user: Self.duration(usage.ru_utime),
            system: Self.duration(usage.ru_stime),
            peak: Cardinal(UInt(usage.ru_maxrss) * Self.unit),
            faults: Faults(
                minor: Cardinal(UInt(usage.ru_minflt)),
                major: Cardinal(UInt(usage.ru_majflt))
            ),
            switches: Switches(
                voluntary: Cardinal(UInt(usage.ru_nvcsw)),
                involuntary: Cardinal(UInt(usage.ru_nivcsw))
            )
        )
    }

    private static var unit: UInt {
        #if canImport(Darwin)
            1
        #else
            1024
        #endif
    }

    private static func duration(_ time: timeval) -> Duration {
        .seconds(Int64(time.tv_sec)) + .microseconds(Int64(time.tv_usec))
    }

    private static func getrusage(_ scope: Scope, _ usage: UnsafeMutablePointer<rusage>) -> Int32 {
        #if canImport(Glibc)
            unsafe Glibc.getrusage(__rusage_who_t(scope.rawValue), usage)
        #elseif canImport(Musl)
            unsafe Musl.getrusage(scope.rawValue, usage)
        #else
            unsafe Darwin.getrusage(scope.rawValue, usage)
        #endif
    }
}
