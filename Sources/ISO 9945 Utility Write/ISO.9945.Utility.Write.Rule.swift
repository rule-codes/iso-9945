#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.Utility.Write {

        public struct Rule {

            public var effect: Effect

            public var values: Swift::Set<Swift::String>

            public var attached: Swift::Set<Swift::String>

            public var inert: Swift::Set<Swift::String>

            public var required: Swift::Set<Swift::String>

            public init(
                _ effect: Effect,
                values: Swift::Set<Swift::String> = [],
                attached: Swift::Set<Swift::String> = [],
                inert: Swift::Set<Swift::String> = [],
                required: Swift::Set<Swift::String> = []
            ) {
                self.effect = effect
                self.values = values
                self.attached = attached
                self.inert = inert
                self.required = required
            }
        }
    }

    extension ISO.`9945`.Utility.Write.Rule: Swift.Sendable {}
    extension ISO.`9945`.Utility.Write.Rule: Swift.Equatable {}
    extension ISO.`9945`.Utility.Write.Rule: Swift.Hashable {}
#endif
