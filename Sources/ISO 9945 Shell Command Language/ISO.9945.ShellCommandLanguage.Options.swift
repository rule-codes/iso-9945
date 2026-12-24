#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage {

        public struct Options: OptionSet, Sendable, Hashable {

            public let rawValue: UInt8

            public init(rawValue: UInt8) {
                self.rawValue = rawValue
            }
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Options {

        public static let bash = Self(rawValue: 1)
    }
#endif
