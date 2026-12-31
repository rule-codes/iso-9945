#if ShellCommandLanguage && !os(Windows)
    public import Path

    extension ISO.`9945`.Utility {

        public struct Write: Hashable {

            public let path: Path

            public let manner: Manner

            public let isLiteral: Swift::Bool

            public init(path: Path, manner: Manner, isLiteral: Swift::Bool = true) {
                self.path = path
                self.manner = manner
                self.isLiteral = isLiteral
            }
        }
    }

    extension ISO.`9945`.Utility.Write: Swift.Sendable {}
#endif
