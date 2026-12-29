#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        mutating func documentBodies() {
            let pending = awaiting
            awaiting = []
            for var document in pending {
                let body = documentBody(of: document)
                document.here.body = Swift::String(decoding: body, as: UTF8.self)
                if document.here.quoting == .none { document.substituted = expansions(in: body) }
                documents.append(document)
            }
        }

        mutating func documentBody(of document: Document) -> [UInt8] {
            let delimiter = Swift::Array(document.here.delimiter.utf8)
            let joins = document.here.quoting == .none
            var body: [UInt8] = []
            while cursor.current != nil {
                let start = cursor.mark
                var line = cursor.line()
                var isJoined = false
                while joins, line.reversed().prefix(while: { $0 == .backslash }).count % 2 == 1, cursor.current != nil {
                    line = line.dropLast() + cursor.line()
                    isJoined = true
                }
                let text = document.stripsTabs ? line.drop { $0 == .tab } : line
                if text.elementsEqual(delimiter) { return body }
                if isInSubstitution, !isJoined, text.starts(with: delimiter) {
                    let rest = text.dropFirst(delimiter.count).drop { $0 == .space || $0 == .tab }
                    if rest.first == .closing || rest.first == .backquote {
                        cursor.reset(to: start)
                        if document.stripsTabs { cursor.skip { $0 == .tab } }
                        for _ in delimiter { cursor.next() }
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
                        guard let pending = command.redirections[index].pending, documents.indices.contains(pending) else { continue }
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
