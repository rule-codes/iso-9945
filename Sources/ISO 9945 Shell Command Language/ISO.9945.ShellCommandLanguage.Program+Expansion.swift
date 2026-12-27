#if ShellCommandLanguage && !os(Windows)
    public import Path

    extension ISO.`9945`.ShellCommandLanguage.Program {

        public func expansions(
            folder: Path,
            home: Swift::String
        ) -> [ISO.`9945`.ShellCommandLanguage.Expansion] {
            var expander = ISO.`9945`.ShellCommandLanguage.Expander(folder: folder, home: home)
            expander.walk(elements)
            return expander.expansions
        }
    }
#endif
