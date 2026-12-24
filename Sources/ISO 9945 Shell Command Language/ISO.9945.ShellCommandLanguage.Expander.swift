#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.ShellCommandLanguage {

        struct Expander {

            var folder: Swift::String

            let home: Swift::String

            var variables: [Swift::String: Swift::String]

            var expansions: [Expansion] = []

            var runs = 1_000
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Expander {

        init(folder: Swift::String, home: Swift::String) {
            self.folder = folder
            self.home = home
            self.variables = ["HOME": home, "PWD": folder]
        }

        mutating func walk(_ elements: [ISO.`9945`.ShellCommandLanguage.Program.Element]) {
            for element in elements {
                switch element {
                case .command(let command):
                    run(command)

                case .isolated(let body):
                    let saved = (folder, variables)
                    walk(body)
                    (folder, variables) = saved

                case .iteration(let name, let words, let body):
                    repeatedly(name: name, words: words, body: body)
                }
            }
        }

        mutating func repeatedly(
            name: Swift::String,
            words: [ISO.`9945`.ShellCommandLanguage.Word]?,
            body: [ISO.`9945`.ShellCommandLanguage.Program.Element]
        ) {
            let values = words.map { $0.flatMap { fields($0) } }
            guard let values, values.count <= runs else {
                variables[name] = nil
                walk(body)
                return
            }
            for value in values {
                runs -= 1
                variables[name] = value.isLiteral ? value.text : nil
                walk(body)
            }
        }

        mutating func run(_ command: ISO.`9945`.ShellCommandLanguage.Command.Simple) {
            var expanded = ISO.`9945`.ShellCommandLanguage.Command.Simple()
            let declares = command.words.first.map { $0.text == "export" || $0.text == "readonly" } ?? false
            for word in command.words {
                if declares, let equals = word.text.firstIndex(of: "="), equals != word.text.startIndex {
                    expanded.words.append(single(word))
                } else {
                    expanded.words += fields(word)
                }
            }
            var assigned = variables
            for assignment in command.assignments {
                let saved = variables
                variables = assigned
                let value = single(assignment.value)
                variables = saved
                assigned[assignment.name] = value.isLiteral ? value.text : nil
                expanded.assignments.append(.init(name: assignment.name, value: value))
            }
            for redirection in command.redirections {
                var target = single(redirection.target)
                if redirection.hereDocument == nil, redirection.target.hasPattern {
                    let matches = fields(redirection.target)
                    if matches.count == 1 { target = matches[0] }
                }
                var changed = ISO.`9945`.ShellCommandLanguage.Redirection(
                    operator: redirection.operator,
                    descriptor: redirection.descriptor,
                    target: target
                )
                changed.hereDocument = redirection.hereDocument
                expanded.redirections.append(changed)
            }
            expansions.append(.init(folder: folder, command: expanded))
            if command.words.isEmpty {
                variables = assigned
                return
            }
            guard let name = expanded.words.first, name.isLiteral else { return }
            switch name.text {
            case "cd", "pushd": change(Swift::Array(expanded.words.dropFirst()))
            case "export", "readonly": declare(expanded.words.dropFirst())
            default: break
            }
        }

        mutating func declare(_ words: ArraySlice<ISO.`9945`.ShellCommandLanguage.Word>) {
            for word in words {
                let text = word.text
                guard let equals = text.firstIndex(of: "=") else { continue }
                let value = Swift::String(text[text.index(after: equals)...])
                variables[Swift::String(text[..<equals])] = word.isLiteral ? value : nil
            }
        }

        mutating func change(_ operands: [ISO.`9945`.ShellCommandLanguage.Word]) {
            let operand = operands.first { !$0.text.hasPrefix("-") || $0.text == "-" }
            guard let operand else {
                folder = home
                variables["PWD"] = folder
                return
            }
            guard operand.isLiteral, operand.text != "-", !operand.text.isEmpty else { return }
            folder = Self.normalized(operand.text.hasPrefix("/") ? operand.text : folder + "/" + operand.text)
            variables["PWD"] = folder
        }

        static func normalized(_ path: Swift::String) -> Swift::String {
            var components: [Swift::Substring] = []
            for component in path.split(separator: "/") {
                if component == "." { continue }
                if component == "..", let last = components.last, last != ".." {
                    components.removeLast()
                } else {
                    components.append(component)
                }
            }
            let joined = components.joined(separator: "/")
            return path.hasPrefix("/") ? "/" + joined : joined
        }
    }
#endif
