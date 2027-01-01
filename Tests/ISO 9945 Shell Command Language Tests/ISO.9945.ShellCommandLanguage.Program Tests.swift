#if ShellCommandLanguage
    import ISO_9945_Shell_Command_Language
    import Standard_Library_Extensions_Test_Support
    import Testing

    private let order = "Sources/Shop SQL/Order.swift"

    private func program(_ text: String, bash: Bool = false) -> ISO.`9945`.ShellCommandLanguage.Program {
        .init(reading: text, options: bash ? .bash : [])
    }

    private func rendered(_ command: ISO.`9945`.ShellCommandLanguage.Command.Simple) -> String {
        let assignments = command.assignments.map { "\($0.name):=\($0.value.text)" }
        let words = command.words.map(\.text)
        let redirections = command.redirections.map {
            "\($0.descriptor.map { "\($0)" } ?? "")\($0.operator.symbol) \($0.target.text)"
        }
        return (assignments + words + redirections).joined(separator: " | ")
    }

    private func read(_ text: String, bash: Bool = false) -> [String] {
        program(text, bash: bash).commands.map(rendered)
    }

    @Suite(.hang)
    struct `ISO.9945.ShellCommandLanguage.Program Tests` {
        @Suite
        struct Unit {
            @Test func `a pipeline and a list give every command in order`() {
                #expect(read("a; b & c && d || e | f\ng") == ["a", "b", "c", "d", "e", "f", "g"])
            }

            @Test func `a subshell and a group in braces`() {
                #expect(read("(cd x; a) && { b; c; }") == ["cd | x", "a", "b", "c"])
            }

            @Test func `the compound commands`() {
                #expect(read("if a; then b; elif c; then d; else e; fi") == ["a", "b", "c", "d", "e"])
                #expect(read("for f in x y; do a \"$f\"; done; b") == ["a | $f", "b"])
                #expect(read("while a; do b; done; until c; do d; done") == ["a", "b", "c", "d"])
                #expect(read("case $x in a|b) c ;; (d) e ;& *) f; esac; g") == ["c", "e", "f", "g"])
                #expect(read("f() { a; }; b") == ["a", "b"])
                #expect(read("! a | b") == ["a", "b"])
            }

            @Test func `command substitution at any depth, in double quotes and in backquotes`() {
                #expect(read("echo \"x $(a $(b \"$(c)\"))\" `d \\`e\\``") == ["c", "b | $(c)", "a | $(b \"$(c)\")", "e", "d | `e`", "echo | x $(a $(b \"$(c)\")) | `d \\`e\\``"])
                #expect(read("x=$(a) b") == ["a", "x:=$(a) | b"])
                #expect(read("echo ${y:-$(a)} $((1 + $(b)))") == ["a", "b", "echo | ${y:-$(a)} | $((1 + $(b)))"])
                #expect(read("echo $( (a); b)") == ["a", "b", "echo | $( (a); b)"])
                #expect(read("echo $( case x in x) a ;; esac ) z") == ["a", "echo | $( case x in x) a ;; esac ) | z"])
            }

            @Test func `assignments, words after quote removal and literalness`() throws {
                let command = try #require(program(#"X=y Z="a b" cmd 'c d'"e"\ f "$g" h*"#).commands.first)
                #expect(command.assignments.map(\.name) == ["X", "Z"])
                #expect(command.assignments.map(\.value.text) == ["y", "a b"])
                #expect(command.words.map(\.text) == ["cmd", "c de f", "$g", "h*"])
                #expect(command.words.map(\.isLiteral) == [true, true, false, false])
                #expect(read("cmd a=b") == ["cmd | a=b"])
            }

            @Test func `redirections with operator, descriptor and target`() {
                #expect(read("a <in >out 2>>log 2>&1 >|c <>d <&0") == ["a | < in | > out | 2>> log | 2>& 1 | >| c | <> d | <& 0"])
                #expect(read("{ a; } > x") == ["> x", "a"])
                #expect(read("for f in y; do a; done >> x") == [">> x", "a"])
                #expect(read("> x") == ["> x"])
            }

            @Test func `here-documents with their body and whether the delimiter was quoted`() throws {
                let commands = program("a <<EOF\n$x $(b)\nEOF\nc <<'E' <<-\"F\"\n$(d)\nE\n\t\te\n\tF\nf").commands
                #expect(commands.map(rendered) == ["b", "a | << EOF", "c | << E | <<- F", "f"])
                #expect(commands[1].hereDocuments.map(\.body) == ["$x $(b)\n"])
                #expect(commands[1].hereDocuments.map(\.quoting) == [.none])
                #expect(commands[2].hereDocuments.map(\.body) == ["$(d)\n", "e\n"])
                #expect(commands[2].hereDocuments.map(\.quoting) == [.double, .double])
            }

            @Test func `a here-document's end may be followed by a parenthesis in a substitution`() throws {
                let commands = program("git commit -m \"$(cat <<'EOF'\nsay )\nEOF)\"; a").commands
                #expect(commands.map(\.words.first?.text) == ["cat", "git", "a"])
                #expect(commands[0].hereDocuments.map(\.body) == ["say )\n"])
            }

            @Test func `a backslash in double quotes is kept unless it escapes`() {
                #expect(read(#"a "\n \$ \` \" \\""#) == [#"a | \n $ ` " \"#])
            }

            @Test func `braces are reserved only where a command word starts`() {
                #expect(read("find . -exec a {} \\; ; echo } {") == ["find | . | -exec | a | {} | ;", "echo | } | {"])
            }

            @Test func `comments and line continuation`() {
                #expect(read("a b#c # d; e\nf \\\ng h\\\ni &\\\n& j # \\\nk") == ["a | b#c", "f | g | hi", "j", "k"])
            }

            @Test func `the constructs of bash under its option`() throws {
                #expect(read("a &> x |& b; c &>>y", bash: true) == ["a | &> x", "b", "c | &>> y"])
                #expect(read("[[ -f x && a > b ]] && c <<< \"$d\"", bash: true) == ["[[ | -f | x | && | a | > | b | ]]", "c | <<< $d"])
                #expect(read(#"a $'b\n\'c\x41'"#, bash: true) == ["a | b\n'cA"])
                #expect(read("diff <(a) >(b)", bash: true) == ["a", "b", "diff | <(a) | >(b)"])
                #expect(read("for ((i=0; i<3; i++)); do a; done; ((i++)); b", bash: true) == ["a", "b"])
                #expect(read("x=(a b); function f { c; }", bash: true) == ["x:=(a b)", "c"])
            }

            @Test func `the escapes of a dollar and an apostrophe`() {
                #expect(
                    read(#"a $'\t\r\a\b\f\v\e\E\u20ac\101\7\"\\\q' $'b\ud800c' $'\x4g'"#, bash: true) == [
                        "a | \t\r\u{7}\u{8}\u{C}\u{B}\u{1B}\u{1B}€A\u{7}\"\\\\q | bc | \u{4}g"
                    ]
                )
            }

            @Test func `the forms of a parameter, its name and its operation`() throws {
                let text = #"a $1 $?$# ${#b} ${!c} ${@} ${#} ${d:-\}} ${e%'}'} ${f#"}"} ${g:-`h`} $ $/ \$i"#
                let command = try #require(program(text).commands.last)
                var parameters: [ISO.`9945`.ShellCommandLanguage.Word.Parameter] = []
                for part in command.words.flatMap(\.parts) {
                    if case .parameter(let parameter) = part { parameters.append(parameter) }
                }
                #expect(read(text).first == "h")
                #expect(command.words.map(\.text).joined(separator: " ") == text.replacing(#"\$i"#, with: "$i"))
                #expect(parameters.map(\.name) == ["1", "?", "#", "b", "c", "@", "#", "d", "e", "f", "g"])
                #expect(
                    parameters.map(\.operation) == ["", "", "", "#", "!", "", "", #":-\}"#, "%'}'", ##"#"}""##, ":-`h`"]
                )
            }

            @Test func `a backslash in backquotes escapes a dollar, a backslash and a backquote`() {
                #expect(read(#"`a \$b \\c \d`"#) == ["a | $b | c | d", #"`a \$b \\c \d`"#])
                #expect(read(#""`a \"b c\"`""#) == ["a | b c", #"`a \"b c\"`"#])
                #expect(read(#"`a \"b c\"`"#) == [#"a | "b | c""#, #"`a \"b c\"`"#])
            }

            @Test func `quotes and escapes inside arithmetic do not end it`() {
                #expect(read(#"a $(('))' + "))" + \) + (1))) b"#) == [#"a | $(('))' + "))" + \) + (1))) | b"#])
                #expect(read("echo $((a); b)") == ["a", "b", "echo | $((a); b)"])
            }

            @Test func `a here-document joins lines, and strips tabs before its end in a substitution`() {
                let bodies = { (text: String) in program(text).commands.flatMap(\.hereDocuments).map(\.body) }
                #expect(bodies("a <<E\nx\\\ny\\\\\nz\\\\\\\nw\nE\nb") == ["xy\\\\\nz\\\\w\n"])
                #expect(bodies("a <<'E'\nx\\\ny\nE\nb") == ["x\\\ny\n"])
                #expect(bodies("a <<E\nx\nE\\\n\nb\n\\\n") == ["x\n"])
                #expect(bodies("a <<E\nx\\\n") == ["x\\\n"])
                #expect(bodies("$(a <<-E\n\ty\n\tE)") == ["y\n"])
                #expect(bodies("$(a <<E\nEx\nE \t)") == ["Ex\n"])
                #expect(bodies("$(a <<E\nx\\\nE)\nE\n)") == ["xE)\n"])
                #expect(bodies("a <<E\nE)\nE\n") == ["E)\n"])
                #expect(read("$(a <<E\nx\nE`b`)") == ["a | << E", "b", "`b`", "$(a <<E\nx\nE`b`)"])
                #expect(read("$(a <<-E\n\tE); b") == ["a | <<- E", "$(a <<-E\n\tE)", "b"])
                #expect(bodies("for x in y; do a <<E\nb\nE\ndone") == ["b\n"])
            }

            @Test func `an operator where a command should start is passed over`() {
                #expect(read("| a") == ["a"])
                #expect(read("& a") == ["a"])
                #expect(read(") a") == ["a"])
                #expect(read("(if a); b") == ["a", "b"])
                #expect(read("a |\n\n b &&\n\n c") == ["a", "b", "c"])
                #expect(read("a ||| b") == ["a", "b"])
            }

            @Test func `a background command stands apart from what follows it`() throws {
                let commands = program("a & b", bash: true).elements
                #expect(commands.count == 2)
                guard case .isolated(let first)? = commands.first else {
                    Issue.record("a runs in a subshell")
                    return
                }
                #expect(first.count == 1)
            }

            @Test func `more constructs of bash under its option`() {
                #expect(read("function f() { a; }; b", bash: true) == ["a", "b"])
                #expect(read("[[ a || b ]]", bash: true) == ["[[ | a | || | b | ]]"])
                #expect(read("[[ a | b & c ]]", bash: true) == ["[[ | a | | | b | & | c | ]]"])
                #expect(read("a+=b c", bash: true) == ["a:=b | c"])
                #expect(read("a+=b c") == ["a+=b | c"])
                #expect(read("for (a); do b; done", bash: true) == ["a", "b"])
                #expect(read("select x in y z; do a; done", bash: true) == ["a"])
            }

            @Test func `a word of digits is a descriptor only before a redirection`() {
                #expect(read("12") == ["12"])
                #expect(read("12 > a 34> b") == ["12 | > a | 34> b"])
            }

            @Test(arguments: [
                ("a |\n \n b", "a | b"), ("a |& b", "a | b"), ("a &&\nb &", "a && b &"), ("! (a) | b", "(a) | b"),
                ("a (b)", "a; (b)"), ("f( ) { a; }; b", "f() { a; }; b"), ("a | f()\n{ b; }", "a | f() { b; }"),
                ("a | function f ( ) { b; }", "a | function f { b; }"), ("a | function f() { b; }", "a | function f { b; }"),
                ("a | function f\n{ b; }", "a | function f { b; }"), ("for x in y\ndo a; done", "for x in y; do a; done"),
                ("for ((;;)) ; do a; done", "for ((;;))\ndo a; done"),
                ("a | ! (b)", "a | (b)"), ("for ((;;)); do a; done", "a"),
            ])
            func `two ways to write one program`(text: String, other: String) {
                #expect(program(text, bash: true).elements == program(other, bash: true).elements)
            }

            @Test func `a redirection after a compound command is of the whole`() {
                #expect(read("if a; then b; fi > c") == ["> c", "a", "b"])
                #expect(read("while a; do b; done > c") == ["> c", "a", "b"])
                #expect(read("case x in x) a ;; y) b; esac > c; d") == ["> c", "a", "b", "d"])
                #expect(read("case x in x) a ;; esac > c") == ["> c", "a"])
                #expect(read("for ((;;)); do a; done > c", bash: true) == ["> c", "a"])
            }

            @Test func `the patterns of a case are no commands`() {
                #expect(read("case $x in\n (a) b ;; esac") == ["b"])
                #expect(read("case $x\nin\n(a) b ;; esac") == ["b"])
                #expect(read("case $x in a # c) d\n) b ;; esac") == ["b"])
            }

            @Test func `a substitution inside bash arithmetic and a loop's head is read`() {
                #expect(read("(( $(a) )); b", bash: true) == ["a", "b"])
                #expect(program("(( $(a) )) | b", bash: true).elements.first == .isolated(program("(a)").elements))
                #expect(read("for ((i=$(a); i<3; i++)); do b; done", bash: true) == ["a", "b"])
                #expect(read("x=(a # )\n b) c", bash: true) == ["x:=(a # )\n b) | c"])
            }

            @Test func `an ampersand where a command should start`() {
                #expect(read("& a", bash: true) == ["a"])
                #expect(read("&> a", bash: true) == ["&> a"])
            }

            @Test func `empty quotes are a word`() {
                #expect(read(#"a "" '' b"#) == ["a |  |  | b"])
                #expect(read("a $'' b", bash: true) == ["a |  | b"])
            }

            @Test func `a here-string is a here-document and an input without bash`() {
                #expect(read("a <<< b") == ["a | <<  | < b"])
            }

            @Test func `brackets are a pattern only when they close`() throws {
                let command = try #require(program("a[b] a[b a]b a?").commands.first)
                #expect(command.words.map(\.isLiteral) == [false, true, true, false])
            }

            @Test func `strict POSIX reads none of them`() {
                #expect(read("a &> x") == ["a", "> x"])
                #expect(read("[[ a && b ]]") == ["[[ | a", "b | ]]"])
                #expect(read(#"a $'b'"#) == ["a | $b"])
            }
        }

        @Suite
        struct `Edge Case` {
            @Test(arguments: [
                "", "'", "\"", "`", "$(", "${", "$((", "((", "a <<", "a <<EOF", ")", "}", ";;", "fi done esac", "case", "case x in", "for", "a |", "a &&", "\\",
                "a >", "[[", "x=(", "echo \"$(a", "((((", "case x in (", "f(", "f()", "$'", "<(",
            ])
            func `text it does not understand is read as far as it can be`(text: String) {
                #expect(program(text).commands.count <= text.utf8.count)
                #expect(program(text, bash: true).commands.count <= text.utf8.count)
            }

            @Test(arguments: ["$(", "(", "{ ", "if ", "for x in y; do ", "case x in x) ", "$((", "((", "f() ", "\"$(", "${a:-", "`", "<(", "[[ ", "a | "])
            func `deep nesting ends`(opening: String) {
                #expect(program(String(repeating: opening, count: 20_000)).commands.count <= 20_000 * opening.count)
                #expect(program(String(repeating: opening, count: 20_000), bash: true).commands.count <= 20_000 * opening.count)
            }

            @Test(arguments: [
                #"${x$(case a in \"#, #"${x$(a=(\"#, #"${x$([[ \"#, #"$(case \"#, #"x=(\"#, #"[[ \"#,
            ])
            func `a text that ends in a backslash inside a construct is read to its end`(text: String) {
                #expect(program(text).commands.count <= text.utf8.count)
                #expect(program(text, bash: true).commands.count <= text.utf8.count)
            }

            @Test func `a line continuation inside an operator does not split it`() {
                #expect(read("a &\\\n> b; c", bash: true) == ["a | &> b", "c"])
                #expect(read("a <\\\n(b)", bash: true) == ["b", "a | <\\\n(b)"])
                #expect(read("a 2\\\n> b >\\\n> c") == ["a | 2> b | >> c"])
            }

            @Test func `a substitution past the deepest level is kept as written`() {
                let inner = #"$(a \) ')' ")\")" (b) c)"#
                let text = String(repeating: "$(", count: 64) + "x " + inner + " d" + String(repeating: ")", count: 64) + "; e"
                #expect(program(text).commands.first?.words.map(\.text) == ["x", inner, "d"])
                #expect(read(text).last == "e")
            }

            @Test func `a text that stops early keeps what was read`() {
                #expect(read("[[ a", bash: true) == ["[[ | a"])
                #expect(read("a $") == ["a | $"])
                #expect(read("echo $((a") == ["a", "echo | $((a"])
                #expect(program("a <<E").commands.flatMap(\.hereDocuments).map(\.delimiter) == ["E"])
            }

            @Test func `a substitution beside another does not raise the deepest level`() {
                let text = String(repeating: "a $(b) $(", count: 70) + "c" + String(repeating: ")", count: 70)
                #expect(!read(text).contains("c"))
                #expect(read(text).contains("b"))
            }

            @Test func `a here-document at the deepest level keeps its body as written`() {
                let text = String(repeating: "$(", count: 64) + "a <<E\n$(b) `c`\nE\n" + String(repeating: ")", count: 64)
                #expect(program(text).commands.flatMap(\.hereDocuments).map(\.body) == ["$(b) `c`\n"])
                #expect(!read(text).contains("b"))
                #expect(!read(text).contains("c"))
            }

            @Test func `substitutions nested as deep as people write them are all read`() {
                let depth = 30
                let text = String(repeating: "a $(", count: depth) + "b" + String(repeating: ")", count: depth)
                let expected = Swift.Array(repeating: "a", count: depth).count
                #expect(program(text).commands.dropFirst().count == expected)
            }
        }

        @Suite(.serialized)
        struct Performance {
            @Test(.bug("https://github.com/rule-codes/Issues/issues/433"))
            func `a text of 200 lines of 300 characters reads in well under a second`() {
                let line = "s=s.replace(\"  a.b # c: \\n  x  y\\n\", \"  'a.b.swift # \") ; " + String(repeating: " ", count: 243)
                let text =
                    "python3 - <<'E'\n" + String(repeating: line + "\n", count: 200) + "open(p,'w').write(s)\nE\n"
                    + String(repeating: line + "\n", count: 200)
                let elapsed = ContinuousClock().measure { _ = program(text, bash: true) }
                #expect(elapsed < .seconds(1))
            }
        }

        @Suite
        struct Integration {
            @Test(arguments: [
                ("cat > 'Sources/Shop SQL/Order.swift' <<'EOF'\nlet a = \"> b.swift\"\nEOF", ["cat | > \(order) | << EOF"]),
                ("cat <<EOF >> \"Sources/Shop SQL/Order.swift\"\nx\nEOF\necho done", ["cat | << EOF | >> \(order)", "echo | done"]),
                ("sed -i '' 's/a/b/' 'Sources/Shop SQL/Order.swift' && swift build 2>&1 | tail -3", ["sed | -i |  | s/a/b/ | \(order)", "swift | build | 2>& 1", "tail | -3"]),
                ("perl -pi -e 's/a/b/' Sources/Shop\\ SQL/Order.swift", ["perl | -pi | -e | s/a/b/ | \(order)"]),
                ("cd Sources; F=\"Shop SQL/Order.swift\"; echo x > \"$F\"", ["cd | Sources", "F:=Shop SQL/Order.swift", "echo | x | > $F"]),
                ("for f in Sources/*/*.swift; do sed -i '' s/a/b/ \"$f\"; done", ["sed | -i |  | s/a/b/ | $f"]),
                ("cp /tmp/New.swift 'Sources/Shop SQL/'", ["cp | /tmp/New.swift | Sources/Shop SQL/"]),
                ("bash -lc \"echo x > Sources/A.swift\"", ["bash | -lc | echo x > Sources/A.swift"]),
                ("git apply <<'E'\n--- a/Sources/Shop SQL/Order.swift\nE", ["git | apply | << E"]),
                ("git mv Old.swift New.swift", ["git | mv | Old.swift | New.swift"]),
                ("dd if=/tmp/x of=Order.swift", ["dd | if=/tmp/x | of=Order.swift"]),
                ("swift format -i Order.swift", ["swift | format | -i | Order.swift"]),
                ("ed Order.swift", ["ed | Order.swift"]),
                ("tee Order.swift Other.txt", ["tee | Order.swift | Other.txt"]),
                ("install /tmp/x Order.swift", ["install | /tmp/x | Order.swift"]),
                ("echo \"$(a > Order.swift)\"", ["a | > Order.swift", "echo | $(a > Order.swift)"]),
                ("if a; then b > Order.swift; fi; for x in y; do c > Order.swift; done", ["a", "b | > Order.swift", "c | > Order.swift"]),
                (
                    "timeout 60 nice -n 5 env -u X xcrun --toolchain swift command exec time a > Order.swift",
                    ["timeout | 60 | nice | -n | 5 | env | -u | X | xcrun | --toolchain | swift | command | exec | time | a | > Order.swift"]
                ),
                ("cat 'Sources/Shop SQL/Order.swift' 2>/dev/null", ["cat | \(order) | 2> /dev/null"]),
                ("grep -rn '> x.swift' Sources", ["grep | -rn | > x.swift | Sources"]),
                ("git diff > /dev/null 2>&1", ["git | diff | > /dev/null | 2>& 1"]),
                ("swift test 2>&1 | grep -i error", ["swift | test | 2>& 1", "grep | -i | error"]),
                ("sed -n 1,20p Package.swift", ["sed | -n | 1,20p | Package.swift"]),
                ("perl -MList::Util=first -ne 'print if /x/' Order.swift", ["perl | -MList::Util=first | -ne | print if /x/ | Order.swift"]),
            ])
            func `the commands that write, and those that do not`(text: String, expected: [String]) {
                #expect(read(text) == expected)
            }

            @Test(arguments: [
                ("swift package update > log 2>&1", ["swift | package | update | > log | 2>& 1"]),
                ("swift package update | tail", ["swift | package | update", "tail"]),
                ("(swift package update)", ["swift | package | update"]),
                ("rm -f Package.resolved && swift package update --dry-run", ["rm | -f | Package.resolved", "swift | package | update | --dry-run"]),
                ("swift package --scratch-path '/a b/c' update", ["swift | package | --scratch-path | /a b/c | update"]),
                ("swift package update --scratch-path \"/a b/c\"", ["swift | package | update | --scratch-path | /a b/c"]),
                ("swift package resolve --scratch-path x", ["swift | package | resolve | --scratch-path | x"]),
                ("swift package edit alpha; swift build --only-use-versions-from-resolved-file", ["swift | package | edit | alpha", "swift | build | --only-use-versions-from-resolved-file"]),
                ("git diff Package.resolved; git rm -q --cached Package.resolved", ["git | diff | Package.resolved", "git | rm | -q | --cached | Package.resolved"]),
                ("git add Package.resolved Sources && git commit -m \"…\"", ["git | add | Package.resolved | Sources", "git | commit | -m | …"]),
                ("grep x Package.resolved | grep revision", ["grep | x | Package.resolved", "grep | revision"]),
                ("gh issue comment 1 -F - <<'E'\n`swift package update alpha`\nE", ["gh | issue | comment | 1 | -F | - | << E"]),
                ("git checkout -- Sources; git -C alpha checkout -q Package.resolved", ["git | checkout | -- | Sources", "git | -C | alpha | checkout | -q | Package.resolved"]),
                (
                    "git restore --source=HEAD Package.resolved; git restore --staged Package.resolved",
                    ["git | restore | --source=HEAD | Package.resolved", "git | restore | --staged | Package.resolved"]
                ),
                (
                    "git stash push -- Package.resolved; git reset --hard origin/main; git checkout main",
                    ["git | stash | push | -- | Package.resolved", "git | reset | --hard | origin/main", "git | checkout | main"]
                ),
                ("swift package update --traits Command --netrc-file f --sanitize address", ["swift | package | update | --traits | Command | --netrc-file | f | --sanitize | address"]),
            ])
            func `the pins that pass`(text: String, expected: [String]) {
                #expect(read(text) == expected)
            }

            @Test(arguments: [
                ("swift package update alpha beta", ["swift | package | update | alpha | beta"]),
                ("cd x && swift package update alpha", ["cd | x", "swift | package | update | alpha"]),
                ("export X=y && swift package update alpha", ["export | X=y", "swift | package | update | alpha"]),
                ("X=y swift package update alpha", ["X:=y | swift | package | update | alpha"]),
                ("swift package resolve alpha --version 1.2.3", ["swift | package | resolve | alpha | --version | 1.2.3"]),
                ("swift package resolve --revision abc123 alpha", ["swift | package | resolve | --revision | abc123 | alpha"]),
                ("git checkout HEAD~1 -- Package.resolved", ["git | checkout | HEAD~1 | -- | Package.resolved"]),
                ("git restore -s origin/main -- Package.resolved", ["git | restore | -s | origin/main | -- | Package.resolved"]),
                ("git show HEAD:Package.resolved > Package.resolved", ["git | show | HEAD:Package.resolved | > Package.resolved"]),
                ("git add -f Package.resolved", ["git | add | -f | Package.resolved"]),
                ("sed -i '' 's/abc/def/' Package.resolved", ["sed | -i |  | s/abc/def/ | Package.resolved"]),
                ("cp ../other/Package.resolved .; mv /tmp/Package.resolved ./", ["cp | ../other/Package.resolved | .", "mv | /tmp/Package.resolved | ./"]),
                ("bash -lc 'swift package update alpha'", ["bash | -lc | swift package update alpha"]),
                ("if a; then swift package update alpha; fi", ["a", "swift | package | update | alpha"]),
                ("x/lane.sh swift package update alpha", ["x/lane.sh | swift | package | update | alpha"]),
                ("perl -0pi -e x Package.resolved; sed -Ei x Package.resolved", ["perl | -0pi | -e | x | Package.resolved", "sed | -Ei | x | Package.resolved"]),
                ("echo \"$(echo x > Package.resolved)\"", ["echo | x | > Package.resolved", "echo | $(echo x > Package.resolved)"]),
            ])
            func `the pins that are refused`(text: String, expected: [String]) {
                #expect(read(text) == expected)
            }

            @Test func `a script on standard input is the body of a here-document`() throws {
                let command = try #require(program("python3 - <<'EOF'\nopen('Package.resolved','w')\nEOF").commands.first)
                #expect(command.words.map(\.text) == ["python3", "-"])
                #expect(command.hereDocuments.map(\.body) == ["open('Package.resolved','w')\n"])
            }
        }
    }
#endif
