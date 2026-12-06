internal import ISO_9945_Shims

extension ISO.`9945`.Glob.Fnmatch {

    public struct Options: OptionSet, Sendable {
        public let rawValue: Int32

        @inlinable
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension ISO.`9945`.Glob.Fnmatch.Options {

    public static let pathname = Self(rawValue: iso9945_fnm_pathname())

    public static let noescape = Self(rawValue: iso9945_fnm_noescape())

    public static let period = Self(rawValue: iso9945_fnm_period())

    public static let casefold = Self(rawValue: iso9945_fnm_casefold())
}

extension Int32 {

    /// The C value `options` stands for.
    @inlinable
    public init(_ options: ISO.`9945`.Glob.Fnmatch.Options) {
        self = options.rawValue
    }
}
