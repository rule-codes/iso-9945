#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage {

        public struct Program: Sendable, Hashable {

            public let elements: [Element]
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Program {

        public init(
            reading text: Swift::String,
            options: ISO.`9945`.ShellCommandLanguage.Options = []
        ) {
            var reader = ISO.`9945`.ShellCommandLanguage.Reader(bytes: Swift::Array(text.utf8), options: options)
            self.init(elements: reader.program())
        }

        public var commands: [ISO.`9945`.ShellCommandLanguage.Command.Simple] {
            var commands: [ISO.`9945`.ShellCommandLanguage.Command.Simple] = []
            Self.collect(elements, into: &commands)
            return commands
        }

        static func collect(
            _ elements: [Element],
            into commands: inout [ISO.`9945`.ShellCommandLanguage.Command.Simple]
        ) {
            for element in elements {
                switch element {
                case .command(let command): commands.append(command)
                case .isolated(let body): collect(body, into: &commands)
                case .iteration(_, _, let body): collect(body, into: &commands)
                }
            }
        }
    }
#endif
