#if ShellCommandLanguage && !os(Windows)
    public import ISO_9945_Shell_Command_Language
    public import Path

    extension ISO.`9945`.Utility.Write.Table {

        public func writes(
            of expansions: [ISO.`9945`.ShellCommandLanguage.Expansion],
            home: Swift::String,
            isFolder: (Path) -> Swift::Bool
        ) -> [ISO.`9945`.Utility.Write] {
            expansions.flatMap { commands(running: $0, home: home) }.flatMap { expansion in
                redirected(expansion) + operated(expansion, isFolder: isFolder)
            }
        }

        func redirected(
            _ expansion: ISO.`9945`.ShellCommandLanguage.Expansion
        ) -> [ISO.`9945`.Utility.Write] {
            expansion.command.redirections.compactMap { redirection in
                let manner: ISO.`9945`.Utility.Write.Manner
                switch redirection.operator {
                case .output, .clobber, .outputAndError: manner = .created
                case .append, .appendOutputAndError: manner = .appended
                case .readWrite: manner = .changed

                case .duplicateOutput:
                    let text = redirection.target.text
                    let isDescriptor = text.utf8.allSatisfy { $0 == UInt8(ascii: "-") || (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }
                    guard redirection.descriptor == nil, redirection.target.isLiteral, !isDescriptor else { return nil }
                    manner = .created

                case .input, .duplicateInput, .hereDocument, .hereDocumentStrippingTabs, .hereString:
                    return nil
                }
                return written(redirection.target.text, isLiteral: redirection.target.isLiteral, manner: manner, in: expansion.folder)
            }
        }

        func operated(
            _ expansion: ISO.`9945`.ShellCommandLanguage.Expansion,
            isFolder: (Path) -> Swift::Bool
        ) -> [ISO.`9945`.Utility.Write] {
            let words = expansion.command.words
            guard let rule = rule(for: words), case .operands(let selection) = rule.effect else { return [] }
            let arguments = ISO.`9945`.Utility.Write.Arguments(words.dropFirst(), rule: rule, endingAtOperand: false)
            guard rule.required.isEmpty || arguments.has(rule.required), !arguments.has(rule.inert) else { return [] }
            let operands = arguments.operands.filter { !$0.text.isEmpty }
            let folder = expansion.folder
            func write(
                _ word: ISO.`9945`.ShellCommandLanguage.Word,
                _ manner: ISO.`9945`.Utility.Write.Manner
            ) -> ISO.`9945`.Utility.Write? {
                written(word.text, isLiteral: word.isLiteral, manner: manner, in: folder)
            }
            switch selection {
            case .every(let manner, let appending, let script):
                var rest = ArraySlice(operands)
                if let script, !arguments.has(script) { rest = rest.dropFirst() }
                let chosen = arguments.has(appending) ? .appended : manner
                return rest.compactMap { write($0, chosen) }

            case .prefixed(let prefix, let manner):
                return operands.compactMap { word in
                    guard word.text.hasPrefix(prefix) else { return nil }
                    let value = Swift::String(word.text.dropFirst(prefix.count))
                    return written(value, isLiteral: word.isLiteral, manner: manner, in: folder)
                }

            case .destination(let removingSources, let linking):
                guard let last = operands.last else { return [] }
                if operands.count == 1 {
                    guard linking else { return [] }
                    return written(Self.name(of: last.text), isLiteral: last.isLiteral, manner: .created, in: folder).map { [$0] } ?? []
                }
                let sources = operands.dropLast()
                guard let target = write(last, .created) else { return [] }
                let isInto = last.text.hasSuffix("/") || sources.count > 1 || isFolder(target.path)
                var writes: [ISO.`9945`.Utility.Write] = []
                if isInto {
                    writes += sources.compactMap { source in
                        written(
                            last.text + "/" + Self.name(of: source.text),
                            isLiteral: last.isLiteral && source.isLiteral,
                            manner: .created,
                            in: folder
                        )
                    }
                } else {
                    writes.append(target)
                }
                if removingSources {
                    writes += sources.compactMap { write($0, .removed) }
                }
                return writes
            }
        }

        func written(
            _ text: Swift::String,
            isLiteral: Swift::Bool,
            manner: ISO.`9945`.Utility.Write.Manner,
            in folder: Path
        ) -> ISO.`9945`.Utility.Write? {
            guard !text.isEmpty else { return nil }
            let joined = !isLiteral || text.hasPrefix("/") ? text : folder.description + "/" + text
            guard let path = Path(checking: joined) else { return nil }
            let normalized = isLiteral ? path.normalized : path
            guard !Self.isDevice(normalized) else { return nil }
            return .init(path: normalized, manner: manner, isLiteral: isLiteral)
        }

        static func name(of text: Swift::String) -> Swift::String {
            var end = text.endIndex
            while end > text.startIndex, text[text.index(before: end)] == "/" { end = text.index(before: end) }
            let path = text[..<end]
            guard let separator = path.lastIndex(of: "/") else { return Swift::String(path) }
            return Swift::String(path[path.index(after: separator)...])
        }

        static func isDevice(_ path: Path) -> Swift::Bool {
            let text = path.description
            return ["/dev/null", "/dev/stdin", "/dev/stdout", "/dev/stderr"].contains(text) || text.hasPrefix("/dev/fd/")
        }
    }
#endif
