#if ShellCommandLanguage && !os(Windows)
    public import ISO_9945_Shell_Command_Language
    public import Path

    extension ISO.`9945`.Utility.Write.Table {

        public func writes(
            of expansions: [ISO.`9945`.ShellCommandLanguage.Expansion],
            home: Swift::String,
            input: Swift::String? = nil,
            reading: (Path) -> Swift::String? = { _ in nil },
            isFolder: (Path) -> Swift::Bool
        ) -> [ISO.`9945`.Utility.Write] {
            expansions.flatMap { outer in
                let inherited = self.input(of: outer, reading: reading) ?? input
                return commands(running: outer, home: home).flatMap { expansion in
                    redirected(expansion)
                        + operated(
                            expansion,
                            input: self.input(of: expansion, reading: reading) ?? inherited,
                            reading: reading,
                            isFolder: isFolder
                        )
                }
            }
        }

        func input(
            of expansion: ISO.`9945`.ShellCommandLanguage.Expansion,
            reading: (Path) -> Swift::String?
        ) -> Swift::String? {
            for redirection in expansion.command.redirections.reversed() where (redirection.descriptor ?? 0) == 0 {
                switch redirection.operator {
                case .hereDocument, .hereDocumentStrippingTabs: return redirection.hereDocument?.body
                case .hereString: return redirection.target.text
                case .input: return read(redirection.target, below: nil, in: expansion.folder, reading: reading)
                default: continue
                }
            }
            return nil
        }

        func read(
            _ word: ISO.`9945`.ShellCommandLanguage.Word,
            below directory: ISO.`9945`.ShellCommandLanguage.Word?,
            in folder: Path,
            reading: (Path) -> Swift::String?
        ) -> Swift::String? {
            let isLiteral = word.isLiteral && directory?.isLiteral ?? true
            guard let file = written(Self.joined(word.text, below: directory), isLiteral: isLiteral, manner: .changed, in: folder), file.isLiteral else {
                return nil
            }
            return reading(file.path)
        }

        static func joined(
            _ name: Swift::String,
            below directory: ISO.`9945`.ShellCommandLanguage.Word?
        ) -> Swift::String {
            guard let directory, !directory.text.isEmpty, !name.isEmpty, !name.hasPrefix("/") else { return name }
            return directory.text + "/" + name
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
                    let isDescriptor = text.utf8.allSatisfy { $0 == UInt8(ascii: "-") || ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) }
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
            input: Swift::String?,
            reading: (Path) -> Swift::String?,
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

            case .patched:
                return patched(arguments, operand: operands.first, input: input, in: folder, reading: reading)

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
            var path = text[...]
            while path.last == "/" { path = path.dropLast() }
            guard let separator = path.lastIndex(of: "/") else { return Swift::String(path) }
            return Swift::String(path[path.index(after: separator)...])
        }

        static func isDevice(_ path: Path) -> Swift::Bool {
            let text = path.description
            return ["/dev/null", "/dev/stdin", "/dev/stdout", "/dev/stderr"].contains(text) || text.hasPrefix("/dev/fd/")
        }
    }
#endif
