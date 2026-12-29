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
                    let outer = descend()
                    defer { depth = outer }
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
            let start = cursor.mark
            cursor.next()
            skipBlanks()
            guard take(.closing) else {
                cursor.reset(to: start)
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
                    cursor.next()
                    var symbol = [byte]
                    if peek() == byte, byte == .ampersand || byte == .pipe {
                        cursor.next()
                        symbol.append(byte)
                    }
                    words.append(.init(parts: [.unquoted(Swift::String(decoding: symbol, as: UTF8.self))]))
                }
            }
        }

        mutating func assignment() -> ISO.`9945`.ShellCommandLanguage.Assignment? {
            guard let first = peek(), first.isName, !first.isDigit else { return nil }
            var end = cursor
            end.skip(while: \.isName)
            var ahead = end
            if isBash, ahead.current == .plus { ahead.next() }
            guard ahead.next() == .equals else { return nil }
            let name = end.text(since: cursor.mark)
            cursor = ahead
            if isBash, peek() == .opening {
                return .init(name: name, value: array())
            }
            return .init(name: name, value: word() ?? .init(parts: [.unquoted("")]))
        }

        mutating func array() -> ISO.`9945`.ShellCommandLanguage.Word {
            let start = cursor.mark
            while true {
                skipLines()
                if take(.closing) || peek() == nil { break }
                if word() == nil { cursor.next() }
            }
            return .init(parts: [.quoted(cursor.text(since: start))])
        }

        mutating func redirection() -> ISO.`9945`.ShellCommandLanguage.Redirection? {
            guard let byte = peek(), byte.isDigit || byte == .less || byte == .greater || byte == .ampersand else { return nil }
            var ahead = cursor
            ahead.skip(while: \.isDigit)
            let digits = ahead.text(since: cursor.mark)
            guard let first = ahead.peek() else { return nil }
            let start = ahead
            ahead.next()
            let second = ahead.peek()
            let isBoth = isBash && first == .ampersand && digits.isEmpty && second == .greater
            guard first == .less || first == .greater || isBoth else { return nil }
            if isBash, first != .ampersand, second == .opening { return nil }
            cursor = start
            let found = redirectionOperator(first)
            skipBlanks()
            let target = word() ?? .init(parts: [.unquoted("")])
            var redirection = ISO.`9945`.ShellCommandLanguage.Redirection(
                operator: found,
                descriptor: Swift::Int(digits),
                target: target
            )
            if found == .hereDocument || found == .hereDocumentStrippingTabs {
                redirection.pending = documents.count + awaiting.count
                awaiting.append(
                    .init(
                        here: .init(delimiter: target.text, quoting: target.isQuoted ? .double : .none, body: ""),
                        stripsTabs: found == .hereDocumentStrippingTabs
                    )
                )
            }
            return redirection
        }

        mutating func redirectionOperator(_ first: UInt8) -> ISO.`9945`.ShellCommandLanguage.Redirection.Operator {
            let start = cursor.mark
            for candidate in ISO.`9945`.ShellCommandLanguage.Redirection.Operator.longerFirst
            where isBash || !candidate.isBash {
                if candidate.symbol.utf8.allSatisfy({ take($0) }) { return candidate }
                cursor.reset(to: start)
            }
            cursor.next()
            return first == .less ? .input : .output
        }
    }
#endif
