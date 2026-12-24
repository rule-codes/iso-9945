#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        static let reserved: Swift::Set<Swift::String> = [
            "!", "{", "}", "if", "then", "elif", "else", "fi", "do", "done", "case", "esac", "while", "until", "for", "in",
        ]

        mutating func reservedWord() -> (word: Swift::String, end: Swift::Int)? {
            _ = peek()
            var next = position
            var word: [UInt8] = []
            while word.count <= 8 {
                while next + 1 < bytes.count, bytes[next] == .backslash, bytes[next + 1] == .newline {
                    next += 2
                }
                guard next < bytes.count, !bytes[next].isDelimiter else { break }
                word.append(bytes[next])
                next += 1
            }
            let text = Swift::String(decoding: word, as: UTF8.self)
            if Self.reserved.contains(text) { return (text, next) }
            if isBash, ["[[", "function", "select"].contains(text) { return (text, next) }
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
                        position += 1
                        return elements
                    }
                    if parentheses > 0 { return elements }
                    position += 1

                case .semicolon:
                    position += 1
                    if stop == .item, peek() == .semicolon || peek() == .ampersand {
                        position += 1
                        _ = take(.ampersand)
                        return elements
                    }

                case .pipe:
                    position += 1

                case .ampersand where !(isBash && peekSecond() == .greater):
                    position += 1

                default:
                    if let reserved = reservedWord() {
                        if reserved.word == stop.rawValue {
                            position = reserved.end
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
                skipBlanks()
                if (peek() == .ampersand && peekSecond() == .ampersand) || (peek() == .pipe && peekSecond() == .pipe) {
                    _ = take()
                    _ = take()
                    skipLines()
                    continue
                }
                if peek() == .ampersand, !(isBash && peekSecond() == .greater) {
                    position += 1
                    return [.isolated(elements)]
                }
                return elements
            }
        }

        mutating func pipeline() -> [Element] {
            var segments = [command()]
            while true {
                skipBlanks()
                guard peek() == .pipe, peekSecond() != .pipe else { break }
                position += 1
                if isBash { _ = take(.ampersand) }
                skipLines()
                segments.append(command())
            }
            guard segments.count > 1 else { return segments[0] }
            return segments.map { .isolated($0) }
        }

        mutating func command() -> [Element] {
            while true {
                skipBlanks()
                if peek() == .opening {
                    if isBash, depth < Self.limit, peekSecond() == .opening, skipArithmetic() != nil {
                        return compound(takeSubstituted())
                    }
                    position += 1
                    guard depth < Self.limit else { continue }
                    depth += 1
                    parentheses += 1
                    let body = list(until: .parenthesis)
                    parentheses -= 1
                    depth -= 1
                    return compound([.isolated(body)])
                }
                guard let reserved = reservedWord() else { return simple() }
                if reserved.word == "[[" { return simple() }
                position = reserved.end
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
            depth += 1
            defer { depth -= 1 }
            return list(until: stop)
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
            if isBash, peek() == .opening, skipArithmetic() != nil {
                let before = takeSubstituted()
                skipBlanks()
                _ = take(.semicolon)
                skipLines()
                return before + nested(.loop)
            }
            let name = word()?.text ?? ""
            skipLines()
            var words: [ISO.`9945`.ShellCommandLanguage.Word]?
            if let reserved = reservedWord(), reserved.word == "in" {
                position = reserved.end
                var listed: [ISO.`9945`.ShellCommandLanguage.Word] = []
                while true {
                    skipBlanks()
                    guard let next = word() else { break }
                    listed.append(next)
                }
                words = listed
            }
            let before = takeSubstituted()
            skipBlanks()
            _ = take(.semicolon)
            skipLines()
            let body = nested(.loop)
            return before + [.iteration(name: name, words: words, body: body)]
        }

        mutating func selection() -> [Element] {
            depth += 1
            defer { depth -= 1 }
            skipBlanks()
            _ = word()
            skipLines()
            if let reserved = reservedWord(), reserved.word == "in" { position = reserved.end }
            var elements = takeSubstituted()
            while true {
                skipLines()
                guard peek() != nil else { return elements }
                if let reserved = reservedWord(), reserved.word == "esac" {
                    position = reserved.end
                    return elements
                }
                _ = take(.opening)
                while true {
                    skipBlanks()
                    if take(.closing) || peek() == .newline || peek() == nil { break }
                    if word() == nil { position += 1 }
                }
                elements += takeSubstituted()
                elements += list(until: .item)
            }
        }
    }
#endif
