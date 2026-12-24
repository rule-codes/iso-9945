#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        mutating func word() -> ISO.`9945`.ShellCommandLanguage.Word? {
            var parts = ISO.`9945`.ShellCommandLanguage.Word.Builder()
            while let byte = peek() {
                if isBash, byte == .less || byte == .greater, peekSecond() == .opening {
                    let start = position
                    position += 1
                    parts.append(substitution(from: start, quoting: .none))
                    continue
                }
                if byte.isDelimiter { break }
                position += 1
                switch byte {
                case .apostrophe:
                    parts.quoted(upTo: .apostrophe, in: &self)

                case .quote:
                    doubleQuoted(into: &parts, closing: .quote)

                case .backslash:
                    if position < bytes.count {
                        parts.quoted(bytes[position])
                        position += 1
                    }

                case .dollar:
                    dollar(into: &parts, quoting: .none)

                case .backquote:
                    parts.append(backquoted(quoting: .none))

                default:
                    parts.unquoted(byte)
                }
            }
            return parts.word()
        }

        mutating func doubleQuoted(
            into parts: inout ISO.`9945`.ShellCommandLanguage.Word.Builder,
            closing: UInt8?
        ) {
            parts.quoted()
            while let byte = take() {
                if byte == closing { return }
                switch byte {
                case .backslash:
                    let next = position < bytes.count ? bytes[position] : nil
                    if let next, next == .dollar || next == .backquote || next == .backslash || next == closing {
                        parts.quoted(next)
                        position += 1
                    } else {
                        parts.quoted(byte)
                    }

                case .dollar:
                    dollar(into: &parts, quoting: .double)

                case .backquote:
                    parts.append(backquoted(quoting: .double))

                default:
                    parts.quoted(byte)
                }
            }
        }

        mutating func dollar(
            into parts: inout ISO.`9945`.ShellCommandLanguage.Word.Builder,
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) {
            let start = position - 1
            guard let byte = peek() else { return parts.literal(.dollar, quoting: quoting) }
            switch byte {
            case .opening:
                if peekSecond() == .opening, depth < Self.limit, let content = skipArithmetic() {
                    collect(content)
                    parts.append(.arithmetic(source: decoded(from: start, to: position), quoting: quoting))
                } else {
                    parts.append(substitution(from: start, quoting: quoting))
                }

            case .leftBrace:
                position += 1
                parts.append(.parameter(braced(from: start, quoting: quoting)))

            case .apostrophe where isBash && quoting == .none:
                position += 1
                ansiQuoted(into: &parts)

            default:
                var name = ""
                if byte.isName && !byte.isDigit {
                    let first = position
                    while let next = peek(), next.isName { position += 1 }
                    name = decoded(from: first, to: position)
                } else if byte.isDigit || byte.isSpecialParameter {
                    position += 1
                    name = decoded(from: position - 1, to: position)
                } else {
                    return parts.literal(.dollar, quoting: quoting)
                }
                let source = decoded(from: start, to: position)
                parts.append(.parameter(.init(name: name, operation: "", source: source, quoting: quoting)))
            }
        }

        mutating func braced(
            from start: Swift::Int,
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) -> ISO.`9945`.ShellCommandLanguage.Word.Parameter {
            let first = position
            if peek() == .hash || peek() == .exclamation, let second = peekSecond(), second != .rightBrace {
                position += 1
            }
            let nameStart = position
            while let next = peek(), next.isName { position += 1 }
            if position == nameStart, let next = peek(), next.isSpecialParameter { position += 1 }
            let name = decoded(from: nameStart, to: position)
            let prefix = decoded(from: first, to: nameStart)
            let operationStart = position
            var ignored = ISO.`9945`.ShellCommandLanguage.Word.Builder()
            depth += 1
            defer { depth -= 1 }
            while let byte = take() {
                if byte == .rightBrace { break }
                switch byte {
                case .backslash:
                    if position < bytes.count { position += 1 }

                case .apostrophe where quoting == .none:
                    ignored.quoted(upTo: .apostrophe, in: &self)

                case .quote:
                    if depth < Self.limit { doubleQuoted(into: &ignored, closing: .quote) }

                case .dollar:
                    if depth < Self.limit { dollar(into: &ignored, quoting: quoting) }

                case .backquote:
                    ignored.append(backquoted(quoting: quoting))

                default:
                    break
                }
            }
            let end = position > operationStart && bytes[position - 1] == .rightBrace ? position - 1 : position
            return .init(
                name: name,
                operation: prefix + decoded(from: operationStart, to: end),
                source: decoded(from: start, to: position),
                quoting: quoting
            )
        }

        mutating func ansiQuoted(into parts: inout ISO.`9945`.ShellCommandLanguage.Word.Builder) {
            parts.quoted()
            while position < bytes.count {
                let byte = bytes[position]
                position += 1
                if byte == .apostrophe { return }
                guard byte == .backslash, position < bytes.count else {
                    parts.quoted(byte)
                    continue
                }
                let escape = bytes[position]
                position += 1
                switch escape {
                case UInt8(ascii: "n"): parts.quoted(.newline)
                case UInt8(ascii: "t"): parts.quoted(.tab)
                case UInt8(ascii: "r"): parts.quoted(.carriageReturn)
                case UInt8(ascii: "a"): parts.quoted(7)
                case UInt8(ascii: "b"): parts.quoted(8)
                case UInt8(ascii: "f"): parts.quoted(12)
                case UInt8(ascii: "v"): parts.quoted(11)
                case UInt8(ascii: "e"), UInt8(ascii: "E"): parts.quoted(27)
                case UInt8(ascii: "x"): number(radix: 16, digits: 2, into: &parts)
                case UInt8(ascii: "u"): number(radix: 16, digits: 4, into: &parts)

                case UInt8(ascii: "0")...UInt8(ascii: "7"):
                    position -= 1
                    number(radix: 8, digits: 3, into: &parts)

                case .backslash, .apostrophe, .quote: parts.quoted(escape)

                default:
                    parts.quoted(.backslash)
                    parts.quoted(escape)
                }
            }
        }

        mutating func number(
            radix: Swift::Int,
            digits: Swift::Int,
            into parts: inout ISO.`9945`.ShellCommandLanguage.Word.Builder
        ) {
            var value: UInt32 = 0
            var count = 0
            while count < digits, position < bytes.count,
                let digit = Swift::Character(Unicode.Scalar(bytes[position])).hexDigitValue, digit < radix
            {
                value = value * UInt32(radix) + UInt32(digit)
                position += 1
                count += 1
            }
            guard let scalar = Unicode.Scalar(value) else { return }
            if value < 256 {
                parts.quoted(UInt8(value))
            } else {
                for byte in Swift::String(scalar).utf8 { parts.quoted(byte) }
            }
        }
    }
#endif
