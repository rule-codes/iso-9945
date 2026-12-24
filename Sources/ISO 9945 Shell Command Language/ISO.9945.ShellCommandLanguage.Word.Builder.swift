#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Word {

        struct Builder {

            var parts: [Part] = []

            var buffer: [UInt8] = []

            var quoting: Quoting?
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Word.Builder {

        mutating func unquoted(_ byte: UInt8) {
            open(.none)
            buffer.append(byte)
        }

        mutating func quoted() {
            open(.double)
        }

        mutating func quoted(_ byte: UInt8) {
            open(.double)
            buffer.append(byte)
        }

        mutating func literal(_ byte: UInt8, quoting: ISO.`9945`.ShellCommandLanguage.Word.Quoting) {
            open(quoting)
            buffer.append(byte)
        }

        mutating func quoted(upTo closing: UInt8, in reader: inout ISO.`9945`.ShellCommandLanguage.Reader) {
            open(.double)
            while reader.position < reader.bytes.count {
                let byte = reader.bytes[reader.position]
                reader.position += 1
                if byte == closing { return }
                buffer.append(byte)
            }
        }

        mutating func append(_ part: ISO.`9945`.ShellCommandLanguage.Word.Part) {
            flush()
            parts.append(part)
        }

        mutating func open(_ next: ISO.`9945`.ShellCommandLanguage.Word.Quoting) {
            if quoting != next { flush() }
            quoting = next
        }

        mutating func flush() {
            guard let quoting else { return }
            let text = Swift::String(decoding: buffer, as: UTF8.self)
            parts.append(quoting == .none ? .unquoted(text) : .quoted(text))
            buffer.removeAll(keepingCapacity: true)
            self.quoting = nil
        }

        mutating func word() -> ISO.`9945`.ShellCommandLanguage.Word? {
            flush()
            return parts.isEmpty ? nil : .init(parts: parts)
        }
    }
#endif
