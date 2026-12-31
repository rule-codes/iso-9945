#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.Utility.Write {

        struct Patch {

            private(set) var targets: [(name: Swift::String, manner: Manner)] = []

            init(_ text: Swift::String, isReversed: Swift::Bool) {
                var first: Swift::Substring?
                var index: Swift::Substring?
                for line in text.split(whereSeparator: \.isNewline) {
                    let before = first
                    first = nil
                    if let before, line.hasPrefix(before.hasPrefix("*** ") ? "--- " : "+++ ") {
                        index = nil
                        append(old: before.dropFirst(4), new: line.dropFirst(4), isReversed: isReversed)
                    } else if line.hasPrefix("--- ") || line.hasPrefix("*** ") && !line.hasSuffix(" ****") {
                        first = line
                    } else if line.hasPrefix("Index: ") {
                        if let index { targets.append((Swift::String(index), .changed)) }
                        index = line.dropFirst(7)
                    }
                }
                if let index { targets.append((Swift::String(index), .changed)) }
            }
        }
    }

    extension ISO.`9945`.Utility.Write.Patch {

        private mutating func append(old: Swift::Substring, new: Swift::Substring, isReversed: Swift::Bool) {
            let source = Self.name(isReversed ? new : old)
            let target = Self.name(isReversed ? old : new)
            if let target {
                targets.append((target, source == nil ? .created : .changed))
            } else if let source {
                targets.append((source, .removed))
            }
        }

        private static func name(_ field: Swift::Substring) -> Swift::String? {
            let name = Swift::String(field.prefix { $0 != "\t" })
            return name == "/dev/null" ? nil : name
        }

        static func stripped(_ name: Swift::String, by count: Swift::String?) -> Swift::String? {
            guard let count else { return ISO.`9945`.Utility.Write.Table.name(of: name) }
            guard let count = Swift::Int(count), count >= 0 else { return nil }
            guard count > 0 else { return name }
            var components = name.split(separator: "/")[...]
            if name.hasPrefix("/") { components.insert("", at: components.startIndex) }
            components = components.dropFirst(count)
            return components.isEmpty ? nil : components.joined(separator: "/")
        }
    }
#endif
