#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Word {

        public enum Quoting: Sendable, Hashable {

            case none

            case double
        }
    }
#endif
