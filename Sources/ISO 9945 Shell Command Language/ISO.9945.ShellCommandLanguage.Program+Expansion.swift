#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.ShellCommandLanguage.Program {

        public func expansions(
            folder: Swift::String,
            home: Swift::String
        ) -> [ISO.`9945`.ShellCommandLanguage.Expansion] {
            var expander = ISO.`9945`.ShellCommandLanguage.Expander(folder: folder, home: home)
            expander.walk(elements)
            return expander.expansions
        }
    }
#endif
