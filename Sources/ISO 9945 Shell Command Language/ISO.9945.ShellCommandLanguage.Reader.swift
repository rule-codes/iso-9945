#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage {

        struct Reader {

            let bytes: [UInt8]

            let options: Options

            var position = 0

            var depth = 0

            var parentheses = 0

            var substitutions = 0

            var substituted: [Program.Element] = []

            var documents: [Document] = []

            var awaiting: [Swift::Int] = []
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Reader {

        typealias Element = ISO.`9945`.ShellCommandLanguage.Program.Element

        static let limit = 64

        init(bytes: [UInt8], options: ISO.`9945`.ShellCommandLanguage.Options) {
            self.bytes = bytes
            self.options = options
        }

        var isBash: Swift::Bool {
            options.contains(.bash)
        }

        mutating func program() -> [Element] {
            var elements = list(until: .end)
            while !awaiting.isEmpty { documentBodies() }
            if !documents.isEmpty { elements = resolve(elements) }
            return elements
        }

        mutating func peek() -> UInt8? {
            while position + 1 < bytes.count, bytes[position] == .backslash, bytes[position + 1] == .newline {
                position += 2
            }
            return position < bytes.count ? bytes[position] : nil
        }

        mutating func peekSecond() -> UInt8? {
            guard peek() != nil else { return nil }
            var next = position + 1
            while next + 1 < bytes.count, bytes[next] == .backslash, bytes[next + 1] == .newline {
                next += 2
            }
            return next < bytes.count ? bytes[next] : nil
        }

        mutating func take() -> UInt8? {
            let byte = peek()
            if byte != nil { position += 1 }
            return byte
        }

        mutating func take(_ byte: UInt8) -> Swift::Bool {
            guard peek() == byte else { return false }
            position += 1
            return true
        }

        mutating func skipBlanks() {
            while let byte = peek() {
                if byte == .space || byte == .tab || byte == .carriageReturn {
                    position += 1
                } else if byte == .hash {
                    while position < bytes.count, bytes[position] != .newline { position += 1 }
                } else {
                    return
                }
            }
        }

        mutating func skipLines() {
            skipBlanks()
            while peek() == .newline {
                newline()
                skipBlanks()
            }
        }

        mutating func newline() {
            guard take(.newline) else { return }
            documentBodies()
        }

        func decoded(from start: Swift::Int, to end: Swift::Int) -> Swift::String {
            Swift::String(decoding: bytes[start..<Swift::max(start, Swift::min(end, bytes.count))], as: UTF8.self)
        }
    }
#endif
