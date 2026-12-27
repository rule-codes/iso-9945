#if ShellCommandLanguage && !os(Windows)
    public import Path

    extension ISO.`9945`.ShellCommandLanguage {

        public struct Expansion: Sendable, Hashable {

            public let folder: Path

            public let command: Command.Simple

            public init(folder: Path, command: Command.Simple) {
                self.folder = folder
                self.command = command
            }
        }
    }
#endif
