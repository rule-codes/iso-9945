#if ShellCommandLanguage && !os(Windows)
    internal import ISO_9945_Shell_Command_Language

    extension ISO.`9945`.Utility.Write {

        struct Arguments {

            var options: [Swift::String: ISO.`9945`.ShellCommandLanguage.Word?] = [:]

            var operands: [ISO.`9945`.ShellCommandLanguage.Word] = []
        }
    }

    extension ISO.`9945`.Utility.Write.Arguments {

        init(
            _ words: ArraySlice<ISO.`9945`.ShellCommandLanguage.Word>,
            rule: ISO.`9945`.Utility.Write.Rule,
            endingAtOperand: Swift::Bool
        ) {
            var rest = words
            var isEnded = false
            while let word = rest.popFirst() {
                let text = word.text
                if !isEnded, text == "--" {
                    isEnded = true
                } else if !isEnded, text.utf8.count > 1, text.hasPrefix("-") {
                    read(text, rule: rule, rest: &rest)
                } else if endingAtOperand {
                    operands = [word] + rest
                    return
                } else {
                    operands.append(word)
                }
            }
        }

        mutating func read(
            _ text: Swift::String,
            rule: ISO.`9945`.Utility.Write.Rule,
            rest: inout ArraySlice<ISO.`9945`.ShellCommandLanguage.Word>
        ) {
            if rule.values.contains(text) {
                options.updateValue(rest.popFirst(), forKey: text)
                return
            }
            if text.hasPrefix("--") {
                let name = text.prefix { $0 != "=" }
                let assigned = text.drop { $0 != "=" }
                options.updateValue(
                    assigned.isEmpty ? nil : .init(literal: Swift::String(assigned.dropFirst())),
                    forKey: Swift::String(name)
                )
                return
            }
            var letters = text.dropFirst()
            while let letter = letters.popFirst() {
                let name = "-\(letter)"
                if rule.values.contains(name) {
                    options.updateValue(letters.isEmpty ? rest.popFirst() : .init(literal: Swift::String(letters)), forKey: name)
                    return
                }
                if rule.attached.contains(name) {
                    options.updateValue(.init(literal: Swift::String(letters)), forKey: name)
                    return
                }
                options.updateValue(nil, forKey: name)
            }
        }

        func has(_ names: Swift::Set<Swift::String>) -> Swift::Bool {
            names.contains { options.keys.contains($0) }
        }

        func value(_ names: Swift::String...) -> ISO.`9945`.ShellCommandLanguage.Word? {
            names.lazy.compactMap { options[$0, default: nil] }.first
        }
    }
#endif
