#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        struct Cursor {

            let bytes: [UInt8]

            private(set) var position = 0

            init(_ bytes: [UInt8]) {
                self.bytes = bytes
            }
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Reader.Cursor {

        var mark: Mark {
            Mark(position: position.magnitude)
        }

        mutating func reset(to mark: Mark) {
            position = Swift::Int(clamping: mark.position)
        }

        var current: UInt8? {
            position < bytes.count ? bytes[position] : nil
        }

        @discardableResult
        mutating func next() -> UInt8? {
            guard position < bytes.count else { return nil }
            let byte = bytes[position]
            position += 1
            return byte
        }

        mutating func skip(while predicate: (UInt8) -> Swift::Bool) {
            while position < bytes.count, predicate(bytes[position]) { position += 1 }
        }

        mutating func skip(past closing: UInt8, escaping: Swift::Bool) {
            while let byte = next() {
                if byte == closing { return }
                if escaping, byte == .backslash { next() }
            }
        }

        mutating func peek() -> UInt8? {
            while position < bytes.count, bytes[position] == .backslash {
                let following = position + 1
                guard following < bytes.count, bytes[following] == .newline else { break }
                position = following + 1
            }
            return current
        }

        mutating func line() -> ArraySlice<UInt8> {
            let start = mark
            skip { $0 != .newline }
            let line = bytes(since: start)
            next()
            return line
        }

        func bytes(since mark: Mark) -> ArraySlice<UInt8> {
            bytes.prefix(position).dropFirst(Swift::Int(clamping: mark.position))
        }

        func text(since mark: Mark) -> Swift::String {
            Swift::String(decoding: bytes(since: mark), as: UTF8.self)
        }
    }
#endif
