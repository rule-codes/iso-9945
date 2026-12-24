#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage {

        public struct Word: Sendable, Hashable {

            public let parts: [Part]

            public init(parts: [Part]) {
                self.parts = parts
            }
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Word {

        public init(literal text: Swift::String) {
            self.init(parts: [.quoted(text)])
        }

        public var text: Swift::String {
            parts.map(\.text).joined()
        }

        public var isLiteral: Swift::Bool {
            parts.allSatisfy(\.isLiteral) && !hasTildePrefix && !hasPattern
        }

        var isQuoted: Swift::Bool {
            parts.contains { part in
                if case .quoted = part { true } else { false }
            }
        }

        var hasTildePrefix: Swift::Bool {
            guard case .unquoted(let first)? = parts.first else { return false }
            return first.hasPrefix("~")
        }

        var hasPattern: Swift::Bool {
            var isBracketOpen = false
            for part in parts {
                guard case .unquoted(let text) = part else { continue }
                for byte in text.utf8 {
                    switch byte {
                    case UInt8(ascii: "*"), UInt8(ascii: "?"): return true
                    case UInt8(ascii: "["): isBracketOpen = true
                    case UInt8(ascii: "]") where isBracketOpen: return true
                    default: break
                    }
                }
            }
            return false
        }
    }
#endif
