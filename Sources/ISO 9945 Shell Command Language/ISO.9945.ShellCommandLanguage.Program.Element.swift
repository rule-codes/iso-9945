#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Program {

        public indirect enum Element: Sendable, Hashable {

            case command(ISO.`9945`.ShellCommandLanguage.Command.Simple)

            case isolated([Element])

            case iteration(name: Swift::String, words: [ISO.`9945`.ShellCommandLanguage.Word]?, body: [Element])
        }
    }
#endif
