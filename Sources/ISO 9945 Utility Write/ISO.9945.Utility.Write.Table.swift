#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.Utility.Write {

        public struct Table {

            public var rules: [Swift::String: Rule]

            public init(rules: [Swift::String: Rule] = [:]) {
                self.rules = rules
            }
        }
    }
#endif
