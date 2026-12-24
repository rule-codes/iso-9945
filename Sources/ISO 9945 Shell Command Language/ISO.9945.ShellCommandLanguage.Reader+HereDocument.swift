#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        mutating func documentBodies() {
            let pending = awaiting
            awaiting = []
            for index in pending {
                let body = documentBody(of: documents[index])
                documents[index].here.body = Swift::String(decoding: body, as: UTF8.self)
                if documents[index].here.quoting == .none {
                    documents[index].substituted = expansions(in: body)
                }
            }
        }

        mutating func documentBody(of document: Document) -> [UInt8] {
            let delimiter = Swift::Array(document.here.delimiter.utf8)
            let joins = document.here.quoting == .none
            var body: [UInt8] = []
            while position < bytes.count {
                var line: [UInt8] = []
                let first = position
                var isJoined = false
                while true {
                    var end = position
                    while end < bytes.count, bytes[end] != .newline { end += 1 }
                    var backslashes = 0
                    while end - backslashes > position, bytes[end - backslashes - 1] == .backslash { backslashes += 1 }
                    line += bytes[position..<end]
                    position = Swift::min(end + 1, bytes.count)
                    guard joins, backslashes % 2 == 1, position < bytes.count else { break }
                    line.removeLast()
                    isJoined = true
                }
                var tabs = 0
                if document.stripsTabs {
                    while tabs < line.count, line[tabs] == .tab { tabs += 1 }
                }
                let text = line[tabs...]
                if text.elementsEqual(delimiter) { return body }
                if substitutions > 0, !isJoined, text.starts(with: delimiter) {
                    let rest = text.dropFirst(delimiter.count).drop { $0 == .space || $0 == .tab }
                    if rest.first == .closing || rest.first == .backquote {
                        position = first + tabs + delimiter.count
                        return body
                    }
                }
                body += text
                body.append(.newline)
            }
            return body
        }

        func resolve(_ elements: [Element]) -> [Element] {
            var resolved: [Element] = []
            resolved.reserveCapacity(elements.count)
            for element in elements {
                switch element {
                case .command(var command):
                    for index in command.redirections.indices {
                        guard let pending = command.redirections[index].pending else { continue }
                        command.redirections[index].pending = nil
                        command.redirections[index].hereDocument = documents[pending].here
                        let substituted = documents[pending].substituted
                        if !substituted.isEmpty { resolved.append(.isolated(substituted)) }
                    }
                    resolved.append(.command(command))

                case .isolated(let body):
                    resolved.append(.isolated(resolve(body)))

                case .iteration(let name, let words, let body):
                    resolved.append(.iteration(name: name, words: words, body: resolve(body)))
                }
            }
            return resolved
        }
    }
#endif
