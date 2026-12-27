#if ShellCommandLanguage && !os(Windows)
    internal import ISO_9945_Glob
    internal import Path

    extension ISO.`9945`.ShellCommandLanguage.Expander {

        func value(of parameter: ISO.`9945`.ShellCommandLanguage.Word.Parameter) -> Swift::String? {
            guard let value = variables[parameter.name] else { return nil }
            let operation = parameter.operation
            if operation.isEmpty { return value }
            if operation.hasPrefix(":-") || operation.hasPrefix(":=") { return value.isEmpty ? nil : value }
            if operation.hasPrefix("-") || operation.hasPrefix("=") { return value }
            return nil
        }

        func tilded(_ word: ISO.`9945`.ShellCommandLanguage.Word) -> [ISO.`9945`.ShellCommandLanguage.Word.Part] {
            guard case .unquoted(let first)? = word.parts.first, word.hasTildePrefix else { return word.parts }
            let rest = first.dropFirst()
            guard rest.hasPrefix("/") || (rest.isEmpty && word.parts.count == 1) else { return word.parts }
            return [.quoted(home), .unquoted(Swift::String(rest))] + word.parts.dropFirst()
        }

        func single(_ word: ISO.`9945`.ShellCommandLanguage.Word) -> ISO.`9945`.ShellCommandLanguage.Word {
            settled(
                tilded(word).map { part in
                    if case .parameter(let parameter) = part, let value = value(of: parameter) { return .quoted(value) }
                    return part
                }
            )
        }

        func fields(_ word: ISO.`9945`.ShellCommandLanguage.Word) -> [ISO.`9945`.ShellCommandLanguage.Word] {
            var fields: [[ISO.`9945`.ShellCommandLanguage.Word.Part]] = []
            var current: [ISO.`9945`.ShellCommandLanguage.Word.Part] = []
            for part in tilded(word) {
                guard case .parameter(let parameter) = part, let value = value(of: parameter) else {
                    if case .unquoted(let text) = part, text.isEmpty { continue }
                    current.append(part)
                    continue
                }
                if parameter.quoting == .double {
                    current.append(.quoted(value))
                    continue
                }
                let pieces = value.split(omittingEmptySubsequences: false) { $0 == " " || $0 == "\t" || $0 == "\n" }
                for index in pieces.indices {
                    if index != pieces.startIndex, !current.isEmpty {
                        fields.append(current)
                        current = []
                    }
                    if !pieces[index].isEmpty { current.append(.unquoted(Swift::String(pieces[index]))) }
                }
            }
            if !current.isEmpty { fields.append(current) }
            return fields.flatMap { matched(.init(parts: $0)) }
        }

        func settled(
            _ parts: [ISO.`9945`.ShellCommandLanguage.Word.Part]
        ) -> ISO.`9945`.ShellCommandLanguage.Word {
            var settled: [ISO.`9945`.ShellCommandLanguage.Word.Part] = []
            var text = ""
            var isOpen = false
            for part in parts {
                switch part {
                case .unquoted(let piece), .quoted(let piece):
                    text += piece
                    isOpen = true

                case .parameter, .substitution, .arithmetic:
                    if isOpen { settled.append(.quoted(text)) }
                    text = ""
                    isOpen = false
                    settled.append(part)
                }
            }
            if isOpen { settled.append(.quoted(text)) }
            return .init(parts: settled)
        }

        func matched(_ field: ISO.`9945`.ShellCommandLanguage.Word) -> [ISO.`9945`.ShellCommandLanguage.Word] {
            guard field.hasPattern, field.parts.allSatisfy(\.isLiteral) else { return [settled(field.parts)] }
            var pattern = ""
            for part in field.parts {
                if case .unquoted(let text) = part {
                    pattern += text
                } else {
                    pattern += Self.escaped(part.text)
                }
            }
            let prefix = pattern.hasPrefix("/") ? "" : folder.description + "/"
            let matches = Self.matches(Self.escaped(prefix) + pattern)
            guard !matches.isEmpty else { return [settled(field.parts)] }
            return matches.map { match in
                .init(literal: match.hasPrefix(prefix) ? Swift::String(match.dropFirst(prefix.count)) : match)
            }
        }

        static func escaped(_ text: Swift::String) -> Swift::String {
            var escaped = ""
            for character in text {
                if character == "*" || character == "?" || character == "[" || character == "]" || character == "\\" {
                    escaped.append("\\")
                }
                escaped.append(character)
            }
            return escaped
        }

        static func matches(_ pattern: Swift::String) -> [Swift::String] {
            do {
                return try Path.scope(pattern) { pattern in
                    try ISO.`9945`.Glob.expand(pattern: pattern)
                }
            } catch {
                return []
            }
        }
    }
#endif
