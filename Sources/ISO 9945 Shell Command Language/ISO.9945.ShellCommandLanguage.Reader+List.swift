#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        static let reserved: Swift::Set<Swift::String> = [
            "!", "{", "}", "if", "then", "elif", "else", "fi", "do", "done", "case", "esac", "while", "until", "for", "in",
        ]

        mutating func reservedWord() -> (word: Swift::String, end: Cursor.Mark)? {
            var ahead = cursor
            var word: [UInt8] = []
            while word.count <= 8, let byte = ahead.peek(), !byte.isDelimiter {
                word.append(byte)
                ahead.next()
            }
            let text = Swift::String(decoding: word, as: UTF8.self)
            if Self.reserved.contains(text) { return (text, ahead.mark) }
            if isBash, ["[[", "function", "select"].contains(text) { return (text, ahead.mark) }
            return nil
        }

        mutating func list(until stop: Stop) -> [Element] {
            var elements: [Element] = []
            while true {
                skipBlanks()
                guard let byte = peek() else { return elements }
                switch byte {
                case .newline:
                    newline()

                case .closing:
                    if stop == .parenthesis {
                        cursor.next()
                        return elements
                    }
                    if isInParentheses { return elements }
                    cursor.next()

                case .semicolon:
                    cursor.next()
                    if stop == .item, peek() == .semicolon || peek() == .ampersand {
                        cursor.next()
                        _ = take(.ampersand)
                        return elements
                    }

                case .pipe:
                    cursor.next()

                case .ampersand where !(isBash && peekSecond() == .greater):
                    cursor.next()

                default:
                    if let reserved = reservedWord() {
                        if reserved.word == stop.rawValue {
                            cursor.reset(to: reserved.end)
                            return elements
                        }
                        if stop == .item, reserved.word == "esac" { return elements }
                    }
                    elements += conditionalList()
                }
            }
        }

        mutating func conditionalList() -> [Element] {
            var elements: [Element] = []
            while true {
                elements += pipeline()
                if (peek() == .ampersand && peekSecond() == .ampersand) || (peek() == .pipe && peekSecond() == .pipe) {
                    cursor.next()
                    _ = peek()
                    cursor.next()
                    skipLines()
                    continue
                }
                if peek() == .ampersand, !(isBash && peekSecond() == .greater) {
                    return [.isolated(elements)]
                }
                return elements
            }
        }

        mutating func pipeline() -> [Element] {
            let first = command()
            var piped: [Element] = []
            while peek() == .pipe, peekSecond() != .pipe {
                cursor.next()
                if isBash { _ = take(.ampersand) }
                skipLines()
                piped.append(.isolated(command()))
            }
            return piped.isEmpty ? first : [.isolated(first)] + piped
        }

        mutating func command() -> [Element] {
            while true {
                skipBlanks()
                if peek() == .opening {
                    if isBash, depth < Self.limit, peekSecond() == .opening, let content = skipArithmetic() {
                        collect(content)
                        return compound(takeSubstituted())
                    }
                    cursor.next()
                    guard depth < Self.limit else { continue }
                    return compound([.isolated(parenthesized())])
                }
                guard let reserved = reservedWord() else { return simple() }
                if reserved.word == "[[" { return simple() }
                cursor.reset(to: reserved.end)
                switch reserved.word {
                case "{": if depth < Self.limit { return compound(nested(.brace)) }
                case "if": if depth < Self.limit { return compound(nested(.conditional)) }
                case "while", "until": if depth < Self.limit { return compound(nested(.loop)) }
                case "for", "select": if depth < Self.limit { return compound(iteration()) }
                case "case": if depth < Self.limit { return compound(selection()) }

                case "function":
                    skipBlanks()
                    _ = word()
                    skipBlanks()
                    if take(.opening) {
                        skipBlanks()
                        _ = take(.closing)
                    }
                    skipLines()

                default: break
                }
            }
        }

        mutating func nested(_ stop: Stop) -> [Element] {
            let outer = descend()
            defer { depth = outer }
            return list(until: stop)
        }

        mutating func parenthesized() -> [Element] {
            let wasInParentheses = isInParentheses
            isInParentheses = true
            defer { isInParentheses = wasInParentheses }
            return nested(.parenthesis)
        }

        mutating func compound(_ body: [Element]) -> [Element] {
            var redirected = ISO.`9945`.ShellCommandLanguage.Command.Simple()
            let outer = takeSubstituted()
            while true {
                skipBlanks()
                guard let redirection = redirection() else { break }
                redirected.redirections.append(redirection)
            }
            var elements = outer + takeSubstituted()
            if !redirected.isEmpty { elements.append(.command(redirected)) }
            return elements + body
        }

        mutating func takeSubstituted() -> [Element] {
            defer { substituted = [] }
            return substituted
        }

        mutating func iteration() -> [Element] {
            skipBlanks()
            if isBash, let content = skipArithmetic() {
                collect(content)
                let before = takeSubstituted()
                return before + nested(.loop)
            }
            let name = word()?.text ?? ""
            skipLines()
            var words: [ISO.`9945`.ShellCommandLanguage.Word]?
            if let reserved = reservedWord(), reserved.word == "in" {
                cursor.reset(to: reserved.end)
                var listed: [ISO.`9945`.ShellCommandLanguage.Word] = []
                while true {
                    skipBlanks()
                    guard let next = word() else { break }
                    listed.append(next)
                }
                words = listed
            }
            let before = takeSubstituted()
            let body = nested(.loop)
            return before + [.iteration(name: name, words: words, body: body)]
        }

        mutating func selection() -> [Element] {
            let outer = descend()
            defer { depth = outer }
            skipBlanks()
            _ = word()
            skipLines()
            if let reserved = reservedWord(), reserved.word == "in" { cursor.reset(to: reserved.end) }
            var elements = takeSubstituted()
            while true {
                skipLines()
                guard peek() != nil else { return elements }
                if let reserved = reservedWord(), reserved.word == "esac" {
                    cursor.reset(to: reserved.end)
                    return elements
                }
                _ = take(.opening)
                while true {
                    skipBlanks()
                    if take(.closing) || peek() == .newline || peek() == nil { break }
                    if word() == nil { cursor.next() }
                }
                elements += takeSubstituted()
                elements += list(until: .item)
            }
        }
    }
#endif
