#if ShellCommandLanguage && !os(Windows)
    internal import ISO_9945_Shell_Command_Language
    internal import Path

    extension ISO.`9945`.Utility.Write.Table {

        func patched(
            _ arguments: ISO.`9945`.Utility.Write.Arguments,
            operand: ISO.`9945`.ShellCommandLanguage.Word?,
            input: Swift::String?,
            in folder: Path,
            reading: (Path) -> Swift::String?
        ) -> [ISO.`9945`.Utility.Write] {
            let directory = arguments.value("-d", "--directory")
            func write(
                _ name: Swift::String,
                isLiteral: Swift::Bool = true,
                _ manner: ISO.`9945`.Utility.Write.Manner
            ) -> ISO.`9945`.Utility.Write? {
                written(
                    Self.joined(name, below: directory),
                    isLiteral: isLiteral && directory?.isLiteral ?? true,
                    manner: manner,
                    in: folder
                )
            }
            if let output = arguments.value("-o", "--output") {
                return [write(output.text, isLiteral: output.isLiteral, .created)].compactMap(\.self)
            }
            var writes: [ISO.`9945`.Utility.Write] = []
            if let operand {
                writes = [write(operand.text, isLiteral: operand.isLiteral, .changed)].compactMap(\.self)
            } else {
                let file = arguments.value("-i", "--input")
                let strip = arguments.value("-p", "--strip")
                let text = if let file { read(file, below: directory, in: folder, reading: reading) } else { input }
                guard let text else { return [] }
                let patch = ISO.`9945`.Utility.Write.Patch(text, isReversed: arguments.has(["-R", "--reverse"]))
                for target in patch.targets {
                    guard let name = ISO.`9945`.Utility.Write.Patch.stripped(target.name, by: strip?.text),
                        let write = write(name, target.manner), !writes.contains(write)
                    else { continue }
                    writes.append(write)
                }
            }
            guard arguments.has(["-b", "--backup"]) else { return writes }
            return writes.flatMap { write in
                guard write.manner == .changed, let copy = Path(checking: write.path.description + ".orig") else { return [write] }
                return [write, .init(path: copy, manner: .created, isLiteral: write.isLiteral)]
            }
        }
    }
#endif
