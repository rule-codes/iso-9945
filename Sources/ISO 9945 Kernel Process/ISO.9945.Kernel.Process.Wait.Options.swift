internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process.Wait {

    public struct Options: OptionSet, Sendable, Hashable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Kernel.Process.Wait.Options {

    public static var no: No { No() }

    public static let untraced = Self(rawValue: WUNTRACED)

    public static let continued = Self(rawValue: WCONTINUED)

    public static let exited = Self(rawValue: WEXITED)

    public static let stopped = Self(rawValue: WSTOPPED)
}

extension Int32 {

    @inlinable
    public init(_ options: ISO.`9945`.Kernel.Process.Wait.Options) {
        self = options.rawValue
    }
}
