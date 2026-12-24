#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        enum Stop: Swift::String {

            case end = ""

            case parenthesis = ")"

            case brace = "}"

            case conditional = "fi"

            case loop = "done"

            case item = ";;"
        }
    }
#endif
