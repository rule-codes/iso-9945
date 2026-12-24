#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        mutating func simple() -> [Element] {
            var command = ISO.`9945`.ShellCommandLanguage.Command.Simple()
            var before = takeSubstituted()
            while true {
                skipBlanks()
                guard let byte = peek() else { break }
                if byte == .newline || byte == .semicolon || byte == .pipe || byte == .closing { break }
                if let redirection = redirection() {
                    command.redirections.append(redirection)
                    continue
                }
                if byte == .ampersand { break }
                if byte == .opening {
                    guard command.words.count == 1, command.assignments.isEmpty, skipEmptyParentheses() else { break }
                    before += takeSubstituted()
                    skipLines()
                    guard depth < Self.limit else { return before }
                    depth += 1
                    defer { depth -= 1 }
                    let body = self.command()
                    return before + [.isolated(body)]
                }
                if command.words.isEmpty, let assignment = assignment() {
                    command.assignments.append(assignment)
                    continue
                }
                guard let next = word() else { break }
                command.words.append(next)
                if isBash, command.words.count == 1, next.parts == [.unquoted("[[")] {
                    command.words += test()
                }
            }
            before += takeSubstituted()
            if !command.isEmpty { before.append(.command(command)) }
            return before
        }

        mutating func skipEmptyParentheses() -> Swift::Bool {
            let start = position
            guard take(.opening) else { return false }
            skipBlanks()
            guard take(.closing) else {
                position = start
                return false
            }
            return true
        }

        mutating func test() -> [ISO.`9945`.ShellCommandLanguage.Word] {
            var words: [ISO.`9945`.ShellCommandLanguage.Word] = []
            while true {
                skipLines()
                guard let byte = peek() else { return words }
                if let next = word() {
                    words.append(next)
                    if next.parts == [.unquoted("]]")] { return words }
                } else {
                    position += 1
                    var symbol = [byte]
                    if peek() == byte, byte == .ampersand || byte == .pipe {
                        position += 1
                        symbol.append(byte)
                    }
                    words.append(.init(parts: [.unquoted(Swift::String(decoding: symbol, as: UTF8.self))]))
                }
            }
        }

        mutating func assignment() -> ISO.`9945`.ShellCommandLanguage.Assignment? {
            _ = peek()
            var next = position
            while next < bytes.count, bytes[next].isName { next += 1 }
            guard next > position, !bytes[position].isDigit, next < bytes.count else { return nil }
            var equals = next
            if isBash, bytes[equals] == .plus { equals += 1 }
            guard equals < bytes.count, bytes[equals] == .equals else { return nil }
            let name = decoded(from: position, to: next)
            position = equals + 1
            if isBash, peek() == .opening {
                return .init(name: name, value: array())
            }
            return .init(name: name, value: word() ?? .init(parts: [.unquoted("")]))
        }

        mutating func array() -> ISO.`9945`.ShellCommandLanguage.Word {
            let start = position
            position += 1
            while true {
                skipLines()
                if take(.closing) || peek() == nil { break }
                if word() == nil { position += 1 }
            }
            return .init(parts: [.quoted(decoded(from: start, to: position))])
        }

        mutating func redirection() -> ISO.`9945`.ShellCommandLanguage.Redirection? {
            _ = peek()
            var next = position
            while next < bytes.count, bytes[next].isDigit { next += 1 }
            guard next < bytes.count else { return nil }
            let first = bytes[next]
            let isBoth = isBash && first == .ampersand && next == position && next + 1 < bytes.count && bytes[next + 1] == .greater
            guard first == .less || first == .greater || isBoth else { return nil }
            if isBash, first != .ampersand, next + 1 < bytes.count, bytes[next + 1] == .opening { return nil }
            let descriptor = Swift::Int(decoded(from: position, to: next))
            position = next
            let start = position
            var found: ISO.`9945`.ShellCommandLanguage.Redirection.Operator?
            for candidate in ISO.`9945`.ShellCommandLanguage.Redirection.Operator.longestFirst
            where isBash || !candidate.isBash {
                position = start
                if candidate.symbol.utf8.allSatisfy({ take($0) }) {
                    found = candidate
                    break
                }
            }
            guard let found else {
                position = start + 1
                return nil
            }
            skipBlanks()
            let target = word() ?? .init(parts: [.unquoted("")])
            var redirection = ISO.`9945`.ShellCommandLanguage.Redirection(
                operator: found,
                descriptor: descriptor,
                target: target
            )
            if found == .hereDocument || found == .hereDocumentStrippingTabs {
                redirection.pending = documents.count
                awaiting.append(documents.count)
                documents.append(
                    .init(
                        here: .init(delimiter: target.text, quoting: target.isQuoted ? .double : .none, body: ""),
                        stripsTabs: found == .hereDocumentStrippingTabs
                    )
                )
            }
            return redirection
        }
    }
#endif
