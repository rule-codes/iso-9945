internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Signal.Information {

    public struct Code: RawRepresentable, Sendable, Equatable, Hashable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Signal.Information.Code {

    public static let exited = Self(rawValue: Int32(truncatingIfNeeded: CLD_EXITED))

    public static let killed = Self(rawValue: Int32(truncatingIfNeeded: CLD_KILLED))

    public static let dumped = Self(rawValue: Int32(truncatingIfNeeded: CLD_DUMPED))

    public static let trapped = Self(rawValue: Int32(truncatingIfNeeded: CLD_TRAPPED))

    public static let stopped = Self(rawValue: Int32(truncatingIfNeeded: CLD_STOPPED))

    public static let continued = Self(rawValue: Int32(truncatingIfNeeded: CLD_CONTINUED))
}
