#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Word {

        public enum Part: Sendable, Hashable {

            case unquoted(Swift::String)

            case quoted(Swift::String)

            case parameter(Parameter)

            case substitution(source: Swift::String, quoting: Quoting)

            case arithmetic(source: Swift::String, quoting: Quoting)
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Word.Part {

        public var text: Swift::String {
            switch self {
            case .unquoted(let text), .quoted(let text): text
            case .parameter(let parameter): parameter.source
            case .substitution(let source, _), .arithmetic(let source, _): source
            }
        }

        public var isLiteral: Swift::Bool {
            switch self {
            case .unquoted, .quoted: true
            case .parameter, .substitution, .arithmetic: false
            }
        }
    }
#endif
