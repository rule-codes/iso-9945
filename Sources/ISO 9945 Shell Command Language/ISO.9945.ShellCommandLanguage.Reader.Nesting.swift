#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        struct Nesting {

            private(set) var depth = 0
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Reader.Nesting {

        mutating func open() {
            depth += 1
        }

        mutating func close() {
            depth -= 1
        }
    }
#endif
