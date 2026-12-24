#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage {

        public struct Redirection: Sendable, Hashable {

            public let `operator`: Operator

            public let descriptor: Swift::Int?

            public let target: Word

            public internal(set) var hereDocument: HereDocument?

            var pending: Swift::Int?
        }
    }
#endif
