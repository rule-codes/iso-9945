#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage {

        struct Reader {

            let options: Options

            var cursor: Cursor

            var depth = 0

            var isInParentheses = false

            var isInSubstitution = false

            var substituted: [Program.Element] = []

            var documents: [Document] = []

            var awaiting: [Document] = []
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Reader {

        typealias Element = ISO.`9945`.ShellCommandLanguage.Program.Element

        static let limit = 64

        init(bytes: [UInt8], options: ISO.`9945`.ShellCommandLanguage.Options) {
            self.options = options
            self.cursor = Cursor(bytes)
        }

        var isBash: Swift::Bool {
            options.contains(.bash)
        }

        mutating func program() -> [Element] {
            finished(list(until: .end))
        }

        mutating func finished(_ elements: [Element]) -> [Element] {
            documentBodies()
            return documents.isEmpty ? elements : resolve(elements)
        }

        mutating func descend() -> Swift::Int {
            let outer = depth
            if outer < Self.limit { depth = outer + 1 }
            return outer
        }

        mutating func peek() -> UInt8? {
            cursor.peek()
        }

        mutating func peekSecond() -> UInt8? {
            var ahead = cursor
            _ = ahead.peek()
            ahead.next()
            return ahead.peek()
        }

        mutating func take(_ byte: UInt8) -> Swift::Bool {
            guard peek() == byte else { return false }
            cursor.next()
            return true
        }

        mutating func skipBlanks() {
            while let byte = peek() {
                if byte == .space || byte == .tab || byte == .carriageReturn {
                    cursor.next()
                } else if byte == .hash {
                    cursor.skip { $0 != .newline }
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
            cursor.next()
            documentBodies()
        }
    }
#endif
