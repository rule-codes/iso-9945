#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        mutating func word() -> ISO.`9945`.ShellCommandLanguage.Word? {
            var parts = ISO.`9945`.ShellCommandLanguage.Word.Builder()
            while let byte = peek() {
                let start = cursor.mark
                if isBash, byte == .less || byte == .greater, peekSecond() == .opening {
                    cursor.next()
                    parts.append(substitution(from: start, quoting: .none))
                    continue
                }
                if byte.isDelimiter { break }
                cursor.next()
                switch byte {
                case .apostrophe:
                    parts.quoted(upTo: .apostrophe, in: &self)

                case .quote:
                    doubleQuoted(into: &parts, closing: .quote)

                case .backslash:
                    if let next = cursor.next() { parts.quoted(next) }

                case .dollar:
                    dollar(from: start, into: &parts, quoting: .none)

                case .backquote:
                    parts.append(backquoted(from: start, quoting: .none))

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
            while let byte = peek() {
                let start = cursor.mark
                cursor.next()
                if byte == closing { return }
                switch byte {
                case .backslash:
                    if let next = cursor.current, next == .dollar || next == .backquote || next == .backslash || next == closing {
                        parts.quoted(next)
                        cursor.next()
                    } else {
                        parts.quoted(byte)
                    }

                case .dollar:
                    dollar(from: start, into: &parts, quoting: .double)

                case .backquote:
                    parts.append(backquoted(from: start, quoting: .double))

                default:
                    parts.quoted(byte)
                }
            }
        }

        mutating func dollar(
            from start: Cursor.Mark,
            into parts: inout ISO.`9945`.ShellCommandLanguage.Word.Builder,
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) {
            guard let byte = peek() else { return parts.literal(.dollar, quoting: quoting) }
            switch byte {
            case .opening:
                if peekSecond() == .opening, depth < Self.limit, let content = skipArithmetic() {
                    collect(content)
                    parts.append(.arithmetic(source: cursor.text(since: start), quoting: quoting))
                } else {
                    parts.append(substitution(from: start, quoting: quoting))
                }

            case .leftBrace:
                cursor.next()
                parts.append(.parameter(braced(from: start, quoting: quoting)))

            case .apostrophe where isBash && quoting == .none:
                cursor.next()
                ansiQuoted(into: &parts)

            default:
                let first = cursor.mark
                let name: Swift::String
                if byte.isName && !byte.isDigit {
                    while let next = peek(), next.isName { cursor.next() }
                    name = cursor.text(since: first)
                } else if byte.isDigit || byte.isSpecialParameter {
                    cursor.next()
                    name = cursor.text(since: first)
                } else {
                    return parts.literal(.dollar, quoting: quoting)
                }
                let source = cursor.text(since: start)
                parts.append(.parameter(.init(name: name, operation: "", source: source, quoting: quoting)))
            }
        }

        mutating func braced(
            from start: Cursor.Mark,
            quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting
        ) -> ISO.`9945`.ShellCommandLanguage.Word.Parameter {
            let first = cursor.mark
            if peek() == .hash || peek() == .exclamation, let second = peekSecond(), second != .rightBrace {
                cursor.next()
            }
            let prefix = cursor.text(since: first)
            let nameStart = cursor.mark
            while let next = peek(), next.isName { cursor.next() }
            var name = cursor.text(since: nameStart)
            if name.isEmpty, let next = peek(), next.isSpecialParameter {
                cursor.next()
                name = cursor.text(since: nameStart)
            }
            let operationStart = cursor.mark
            var ignored = ISO.`9945`.ShellCommandLanguage.Word.Builder()
            let outer = descend()
            defer { depth = outer }
            while let byte = peek() {
                let start = cursor.mark
                cursor.next()
                if byte == .rightBrace { break }
                switch byte {
                case .backslash:
                    cursor.next()

                case .apostrophe where quoting == .none:
                    ignored.quoted(upTo: .apostrophe, in: &self)

                case .quote:
                    if depth < Self.limit { doubleQuoted(into: &ignored, closing: .quote) }

                case .dollar:
                    if depth < Self.limit { dollar(from: start, into: &ignored, quoting: quoting) }

                case .backquote:
                    ignored.append(backquoted(from: start, quoting: quoting))

                default:
                    break
                }
            }
            var operation = cursor.bytes(since: operationStart)
            if operation.last == .rightBrace { operation = operation.dropLast() }
            return .init(
                name: name,
                operation: prefix + Swift::String(decoding: operation, as: UTF8.self),
                source: cursor.text(since: start),
                quoting: quoting
            )
        }

        mutating func ansiQuoted(into parts: inout ISO.`9945`.ShellCommandLanguage.Word.Builder) {
            parts.quoted()
            while let byte = cursor.next() {
                if byte == .apostrophe { return }
                let start = cursor.mark
                guard byte == .backslash, let escape = cursor.next() else {
                    parts.quoted(byte)
                    continue
                }
                switch escape {
                case UInt8(ascii: "n"): parts.quoted(.newline)
                case UInt8(ascii: "t"): parts.quoted(.tab)
                case UInt8(ascii: "r"): parts.quoted(.carriageReturn)
                case UInt8(ascii: "a"): parts.quoted(7)
                case UInt8(ascii: "b"): parts.quoted(8)
                case UInt8(ascii: "f"): parts.quoted(12)
                case UInt8(ascii: "v"): parts.quoted(11)
                case UInt8(ascii: "e"), UInt8(ascii: "E"): parts.quoted(27)
                case UInt8(ascii: "x"): number(bits: 4, digits: 2, into: &parts)
                case UInt8(ascii: "u"): number(bits: 4, digits: 4, into: &parts)

                case UInt8(ascii: "0")...UInt8(ascii: "7"):
                    cursor.reset(to: start)
                    number(bits: 3, digits: 3, into: &parts)

                case .backslash, .apostrophe, .quote: parts.quoted(escape)

                default:
                    parts.quoted(.backslash)
                    parts.quoted(escape)
                }
            }
        }

        mutating func number(
            bits: UInt32,
            digits: Swift::Int,
            into parts: inout ISO.`9945`.ShellCommandLanguage.Word.Builder
        ) {
            var value: UInt32 = 0
            var count = 0
            while count < digits, let byte = cursor.current,
                let digit = Swift::Character(Unicode.Scalar(byte)).hexDigitValue, digit < 1 << bits
            {
                value = value << bits | UInt32(digit)
                cursor.next()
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
