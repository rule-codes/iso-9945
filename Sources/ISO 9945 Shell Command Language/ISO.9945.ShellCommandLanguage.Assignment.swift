#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage {

        public struct Assignment: Sendable, Hashable {

            public let name: Swift::String

            public let value: Word
        }
    }
#endif
