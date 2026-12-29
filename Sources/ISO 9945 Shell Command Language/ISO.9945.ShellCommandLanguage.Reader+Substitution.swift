#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        mutating func substitution(
            from start: Cursor.Mark,
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) -> ISO.`9945`.ShellCommandLanguage.Word.Part {
            guard depth < Self.limit else {
                skipBalanced()
                return .substitution(source: cursor.text(since: start), quoting: quoting)
            }
            cursor.next()
            let outer = takeSubstituted()
            let wasInSubstitution = isInSubstitution
            isInSubstitution = true
            let body = parenthesized()
            isInSubstitution = wasInSubstitution
            substituted = outer
            if !body.isEmpty { substituted.append(.isolated(body)) }
            return .substitution(source: cursor.text(since: start), quoting: quoting)
        }

        mutating func backquoted(
            from start: Cursor.Mark,
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) -> ISO.`9945`.ShellCommandLanguage.Word.Part {
            var content: [UInt8] = []
            while let byte = cursor.next() {
                if byte == .backquote { break }
                if byte == .backslash, let next = cursor.current,
                    next == .backquote || next == .backslash || next == .dollar || (quoting == .double && next == .quote)
                {
                    content.append(next)
                    cursor.next()
                    continue
                }
                content.append(byte)
            }
            if depth < Self.limit {
                var inner = Self(bytes: content, options: options)
                inner.depth = depth + 1
                inner.isInSubstitution = true
                let body = inner.program()
                if !body.isEmpty { substituted.append(.isolated(body)) }
            }
            return .substitution(source: cursor.text(since: start), quoting: quoting)
        }

        mutating func skipBalanced() {
            var nesting = Nesting()
            while let byte = peek() {
                cursor.next()
                switch byte {
                case .backslash:
                    cursor.next()

                case .apostrophe, .quote, .backquote:
                    cursor.skip(past: byte, escaping: byte != .apostrophe)

                case .opening:
                    nesting.open()

                case .closing:
                    nesting.close()
                    if nesting.depth <= 0 { return }

                default:
                    break
                }
            }
        }

        mutating func skipArithmetic() -> [UInt8]? {
            let start = cursor.mark
            guard take(.opening), take(.opening) else {
                cursor.reset(to: start)
                return nil
            }
            let first = cursor.mark
            var nesting = Nesting()
            while let byte = peek() {
                cursor.next()
                switch byte {
                case .backslash:
                    cursor.next()

                case .apostrophe, .quote:
                    cursor.skip(past: byte, escaping: false)

                case .opening:
                    nesting.open()

                case .closing:
                    nesting.close()
                    if nesting.depth < 0 {
                        let content = cursor.bytes(since: first).dropLast()
                        if take(.closing) { return Swift::Array(content) }
                        cursor.reset(to: start)
                        return nil
                    }

                default:
                    break
                }
            }
            cursor.reset(to: start)
            return nil
        }

        mutating func collect(_ content: [UInt8]) {
            substituted += expansions(in: content)
        }

        func expansions(in content: [UInt8]) -> [Element] {
            guard content.contains(where: { $0 == .dollar || $0 == .backquote }) else { return [] }
            var inner = Self(bytes: content, options: options)
            inner.depth = depth
            _ = inner.descend()
            inner.isInSubstitution = true
            var parts = ISO.`9945`.ShellCommandLanguage.Word.Builder()
            inner.doubleQuoted(into: &parts, closing: nil)
            return inner.finished(inner.takeSubstituted())
        }
    }
#endif
