#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Word {

        public struct Parameter: Sendable, Hashable {

            public let name: Swift::String

            public let operation: Swift::String

            public let source: Swift::String

            public let quoting: Quoting
        }
    }
#endif
