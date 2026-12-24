#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Redirection {

        public struct HereDocument: Sendable, Hashable {

            public let delimiter: Swift::String

            public let quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting

            public internal(set) var body: Swift::String
        }
    }
#endif
