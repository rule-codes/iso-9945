#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.ShellCommandLanguage {

        public struct Expansion: Sendable, Hashable {

            public let folder: Swift::String

            public let command: Command.Simple

            public init(folder: Swift::String, command: Command.Simple) {
                self.folder = folder
                self.command = command
            }
        }
    }
#endif
