#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Reader {

        struct Document {

            var here: ISO.`9945`.ShellCommandLanguage.Redirection.HereDocument

            let stripsTabs: Swift::Bool

            var substituted: [ISO.`9945`.ShellCommandLanguage.Program.Element] = []
        }
    }
#endif
