#if ShellCommandLanguage && !os(Windows)
    import ISO_9945_Shell_Command_Language
    import Path
    import Testing

    private func rendered(_ command: ISO.`9945`.ShellCommandLanguage.Command.Simple) -> String {
        let assignments = command.assignments.map { "\($0.name):=\($0.value.text)" }
        let words = command.words.map(\.text)
        let redirections = command.redirections.map { "\($0.operator.symbol) \($0.target.text)" }
        return (assignments + words + redirections).joined(separator: " | ")
    }

    private var root: String {
        #filePath.split(separator: "/", omittingEmptySubsequences: false).dropLast(3).joined(separator: "/")
    }

    private func expanded(_ text: String, in folder: String) -> [String] {
        guard let path = Path(checking: folder) else { return [] }
        return expanded(text, folder: path)
    }

    private func expanded(_ text: String, folder: Path = "/w") -> [String] {
        ISO.`9945`.ShellCommandLanguage.Program(reading: text).expansions(folder: folder, home: "/h").map { "\($0.folder): \(rendered($0.command))" }
    }

    @Suite(.timeLimit(.minutes(1)))
    struct `ISO.9945.ShellCommandLanguage.Expansion Tests` {
        @Suite
        struct Unit {
            @Test func `variables assigned earlier in the same text`() {
                #expect(expanded("F='a b'; c \"$F\" $F ${F} '$F' \\$F") == ["/w: F:=a b", "/w: c | a b | a | b | a | b | $F | $F"])
                #expect(expanded("D=x; F=$D/y; export G=\"$F z\"; a > $G") == ["/w: D:=x", "/w: F:=x/y", "/w: export | G=x/y z", "/w: a | > x/y z"])
                #expect(expanded("a ${U:-d} $U \"$(b)\"") == ["/w: b", "/w: a | ${U:-d} | $U | $(b)"])
                #expect(expanded("F=x a $F; b $F").suffix(1) == ["/w: b | $F"])
            }

            @Test func `a change of folder holds for what follows, and not outside a subshell`() {
                #expect(
                    expanded("cd a; b; (cd c && d); e; cd /x/y/..; f; cd; g") == [
                        "/w: cd | a", "/w/a: b", "/w/a: cd | c", "/w/a/c: d", "/w/a: e", "/w/a: cd | /x/y/..", "/x: f", "/x: cd", "/h: g",
                    ]
                )
                #expect(expanded("cd a | b; echo $(cd c); d") == ["/w: cd | a", "/w: b", "/w: cd | c", "/w: echo | $(cd c)", "/w: d"])
            }

            @Test func `a loop gives one run per word`() {
                #expect(expanded("for x in a 'b c'; do d \"$x\"; done") == ["/w: d | a", "/w: d | b c"])
                #expect(expanded("for x in $(a); do b \"$x\"; done") == ["/w: a", "/w: b | $x"])
            }

            @Test func `the tilde is the home folder`() {
                #expect(expanded("a ~ ~/b '~' x~ > ~/c; D=~/d") == ["/w: a | /h | /h/b | ~ | x~ | > /h/c", "/w: D:=/h/d"])
            }

            @Test func `pathname expansion`() {
                let folder = root
                #expect(
                    expanded("a 'Sources/ISO 9945 Shims'/* '*' none*", in: folder) == [
                        "\(folder): a | Sources/ISO 9945 Shims/include | Sources/ISO 9945 Shims/shim.c | * | none*"
                    ]
                )
                #expect(
                    expanded("cd 'Sources/ISO 9945 Shims'; for f in s*.c; do b > \"$f\"; done", in: folder).suffix(1) == [
                        "\(folder)/Sources/ISO 9945 Shims: b | > shim.c"
                    ]
                )
            }
        }

        @Suite
        struct `Edge Case` {
            @Test func `loops in loops stay bounded`() {
                let words = String(repeating: " a", count: 100)
                let text = "for x in\(words); do for y in\(words); do for z in\(words); do b; done; done; done"
                #expect(expanded(text).count < 20_000)
            }
        }
    }
#endif
