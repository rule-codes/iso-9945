#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Command {

        public struct Simple: Sendable, Hashable {

            public internal(set) var assignments: [ISO.`9945`.ShellCommandLanguage.Assignment] = []

            public internal(set) var words: [ISO.`9945`.ShellCommandLanguage.Word] = []

            public internal(set) var redirections: [ISO.`9945`.ShellCommandLanguage.Redirection] = []
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Command.Simple {

        public var hereDocuments: [ISO.`9945`.ShellCommandLanguage.Redirection.HereDocument] {
            redirections.compactMap(\.hereDocument)
        }

        var isEmpty: Swift::Bool {
            assignments.isEmpty && words.isEmpty && redirections.isEmpty
        }
    }
#endif
