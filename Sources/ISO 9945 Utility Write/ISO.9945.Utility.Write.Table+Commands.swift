#if ShellCommandLanguage && !os(Windows)
    public import ISO_9945_Shell_Command_Language

    extension ISO.`9945`.Utility.Write.Table {

        public func commands(
            running expansion: ISO.`9945`.ShellCommandLanguage.Expansion,
            home: Swift::String
        ) -> [ISO.`9945`.ShellCommandLanguage.Expansion] {
            commands(running: expansion, home: home, depth: 0)
        }

        func commands(
            running expansion: ISO.`9945`.ShellCommandLanguage.Expansion,
            home: Swift::String,
            depth: Swift::Int
        ) -> [ISO.`9945`.ShellCommandLanguage.Expansion] {
            let words = expansion.command.words
            guard let rule = rule(for: words) else { return [expansion] }
            switch rule.effect {
            case .operands:
                return [expansion]

            case .command(let skipping, let assignments, let replacing):
                let arguments = ISO.`9945`.Utility.Write.Arguments(words.dropFirst(), rule: rule, endingAtOperand: true)
                guard !arguments.has(rule.inert) else { return [expansion] }
                var rest = arguments.operands.dropFirst(Swift::Int(clamping: skipping))
                if assignments {
                    rest = rest.drop { $0.text == "-" || $0.text.contains("=") }
                }
                guard !rest.isEmpty else { return [expansion] }
                var run = Swift::Array(rest)
                if let replacing, let value = arguments.options[replacing], let placeholder = value?.text, !placeholder.isEmpty {
                    run = run.map { word in
                        word.text.contains(placeholder) ? .init(parts: [.substitution(source: word.text, quoting: .none)]) : word
                    }
                }
                let inner = ISO.`9945`.ShellCommandLanguage.Expansion(
                    folder: expansion.folder,
                    command: .init(words: run)
                )
                return [expansion] + commands(running: inner, home: home, depth: depth)

            case .text(let option, let options):
                let arguments = ISO.`9945`.Utility.Write.Arguments(words.dropFirst(), rule: rule, endingAtOperand: true)
                guard depth < 3, arguments.has([option]), let text = arguments.operands.first?.text else {
                    return [expansion]
                }
                let program = ISO.`9945`.ShellCommandLanguage.Program(reading: text, options: options)
                return [expansion]
                    + program.expansions(folder: expansion.folder, home: home).flatMap {
                        commands(running: $0, home: home, depth: depth + 1)
                    }
            }
        }

        func rule(for words: [ISO.`9945`.ShellCommandLanguage.Word]) -> ISO.`9945`.Utility.Write.Rule? {
            guard let first = words.first, first.isLiteral else { return nil }
            return rules[Self.name(of: first.text)]
        }
    }
#endif
