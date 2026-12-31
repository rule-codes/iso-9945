#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.Utility.Write {

        public enum Manner: Hashable, CaseIterable {

            case created

            case appended

            case changed

            case removed
        }
    }

    extension ISO.`9945`.Utility.Write.Manner: Swift.Sendable {}
#endif
