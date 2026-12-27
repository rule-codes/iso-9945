internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Poll {

    public struct Events: OptionSet, Sendable, Equatable, Hashable {
        public let rawValue: Int16

        public init(rawValue: Int16) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Poll.Events {

    public static let input = Self(rawValue: Int16(truncatingIfNeeded: POLLIN))

    public static let priority = Self(rawValue: Int16(truncatingIfNeeded: POLLPRI))

    public static let output = Self(rawValue: Int16(truncatingIfNeeded: POLLOUT))
}

extension ISO.`9945`.Kernel.Poll.Events {

    public static let error = Self(rawValue: Int16(truncatingIfNeeded: POLLERR))

    public static let hangUp = Self(rawValue: Int16(truncatingIfNeeded: POLLHUP))

    public static let invalid = Self(rawValue: Int16(truncatingIfNeeded: POLLNVAL))
}

extension Int16 {

    @inlinable
    public init(_ events: ISO.`9945`.Kernel.Poll.Events) {
        self = events.rawValue
    }
}
