#if ShellCommandLanguage && !os(Windows)
    public import ISO_9945_Shell_Command_Language

    extension ISO.`9945`.Utility.Write.Rule {

        public enum Effect: Hashable {

            case operands(Operands)

            case command(skipping: Swift::UInt = 0, assignments: Swift::Bool = false, replacing: Swift::String? = nil)

            case text(option: Swift::String, options: ISO.`9945`.ShellCommandLanguage.Options = [])
        }
    }

    extension ISO.`9945`.Utility.Write.Rule.Effect: Swift.Sendable {}
#endif
