#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.Utility.Write.Rule {

        public enum Operands: Hashable {

            case every(
                ISO.`9945`.Utility.Write.Manner,
                appending: Swift::Set<Swift::String> = [],
                script: Swift::Set<Swift::String>? = nil
            )

            case destination(removingSources: Swift::Bool = false, linking: Swift::Bool = false)

            case prefixed(Swift::String, ISO.`9945`.Utility.Write.Manner)

            case patched
        }
    }

    extension ISO.`9945`.Utility.Write.Rule.Operands: Swift.Sendable {}
#endif
