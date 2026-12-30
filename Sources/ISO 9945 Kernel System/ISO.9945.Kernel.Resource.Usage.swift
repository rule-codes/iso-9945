public import Cardinal
public import Error
internal import ISO_9945_C_Library
import Product_Macro

extension ISO.`9945`.Kernel.Resource {

    @Memberwise
    public struct Usage: Sendable, Hashable {

        public var user: Duration

        public var system: Duration

        public var peak: Cardinal

        public var faults: Faults

        public var switches: Switches
    }
}

extension ISO.`9945`.Kernel.Resource.Usage {

    public static func get(_ scope: Scope) throws(Error::Error) -> Self {
        var usage = rusage()
        guard unsafe ISO_9945_C_Library::getrusage(Int32(scope), &usage) == 0 else {
            throw Error::Error(code: .posix(errno))
        }
        return Self(
            user: Self.duration(usage.ru_utime),
            system: Self.duration(usage.ru_stime),
            peak: Cardinal(UInt(bitPattern: usage.ru_maxrss) &* Self.unit),
            faults: Faults(
                minor: Cardinal(UInt(bitPattern: usage.ru_minflt)),
                major: Cardinal(UInt(bitPattern: usage.ru_majflt))
            ),
            switches: Switches(
                voluntary: Cardinal(UInt(bitPattern: usage.ru_nvcsw)),
                involuntary: Cardinal(UInt(bitPattern: usage.ru_nivcsw))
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
}
