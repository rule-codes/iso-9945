#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        mutating func substitution(
            from start: Swift::Int,
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) -> ISO.`9945`.ShellCommandLanguage.Word.Part {
            guard depth < Self.limit else {
                skipBalanced()
                return .substitution(source: decoded(from: start, to: position), quoting: quoting)
            }
            position += 1
            let outer = takeSubstituted()
            depth += 1
            parentheses += 1
            substitutions += 1
            let body = list(until: .parenthesis)
            substitutions -= 1
            parentheses -= 1
            depth -= 1
            substituted = outer
            if !body.isEmpty { substituted.append(.isolated(body)) }
            return .substitution(source: decoded(from: start, to: position), quoting: quoting)
        }

        mutating func backquoted(
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) -> ISO.`9945`.ShellCommandLanguage.Word.Part {
            let start = position - 1
            var content: [UInt8] = []
            while position < bytes.count {
                let byte = bytes[position]
                position += 1
                if byte == .backquote { break }
                if byte == .backslash, position < bytes.count {
                    let next = bytes[position]
                    if next == .backquote || next == .backslash || next == .dollar || (quoting == .double && next == .quote) {
                        content.append(next)
                        position += 1
                        continue
                    }
                }
                content.append(byte)
            }
            if depth < Self.limit {
                var inner = Self(bytes: content, options: options)
                inner.depth = depth + 1
                inner.substitutions = 1
                let body = inner.program()
                if !body.isEmpty { substituted.append(.isolated(body)) }
            }
            return .substitution(source: decoded(from: start, to: position), quoting: quoting)
        }

        mutating func skipBalanced() {
            var open = 0
            while let byte = take() {
                switch byte {
                case .backslash:
                    if position < bytes.count { position += 1 }

                case .apostrophe, .quote, .backquote:
                    while position < bytes.count, bytes[position] != byte {
                        position += bytes[position] == .backslash && byte != .apostrophe ? 2 : 1
                    }
                    position = Swift::min(position + 1, bytes.count)

                case .opening:
                    open += 1

                case .closing:
                    open -= 1
                    if open <= 0 { return }

                default:
                    break
                }
            }
        }

        mutating func skipArithmetic() -> [UInt8]? {
            let start = position
            guard take(.opening), take(.opening) else {
                position = start
                return nil
            }
            let first = position
            var open = 2
            while let byte = take() {
                switch byte {
                case .backslash:
                    if position < bytes.count { position += 1 }

                case .apostrophe, .quote:
                    while position < bytes.count, bytes[position] != byte { position += 1 }
                    position = Swift::min(position + 1, bytes.count)

                case .opening:
                    open += 1

                case .closing:
                    open -= 1
                    if open == 1 {
                        let end = position - 1
                        if take(.closing) { return Swift::Array(bytes[first..<end]) }
                        position = start
                        return nil
                    }

                default:
                    break
                }
            }
            position = start
            return nil
        }

        mutating func collect(_ content: [UInt8]) {
            substituted += expansions(in: content)
        }

        func expansions(in content: [UInt8]) -> [Element] {
            guard depth < Self.limit, content.contains(where: { $0 == .dollar || $0 == .backquote }) else { return [] }
            var inner = Self(bytes: content, options: options)
            inner.depth = depth + 1
            inner.substitutions = 1
            var parts = ISO.`9945`.ShellCommandLanguage.Word.Builder()
            inner.doubleQuoted(into: &parts, closing: nil)
            let elements = inner.takeSubstituted()
            return inner.documents.isEmpty ? elements : inner.resolve(elements)
        }
    }
#endif
