#if ShellCommandLanguage && !os(Windows)
    import ISO_9945_Utility_Write
    import Testing

    private let order = "/w/Sources/Shop SQL/Order.swift"

    private var extended: ISO.`9945`.Utility.Write.Table {
        var table = ISO.`9945`.Utility.Write.Table.posix
        table.rules["sed"] = .init(
            .operands(.every(.changed, script: ["-e", "-f"])),
            values: ["-e", "-f"],
            attached: ["-i"],
            required: ["-i", "--in-place"]
        )
        table.rules["perl"] = .init(
            .operands(.every(.changed, script: ["-e", "-E"])),
            values: ["-e", "-E"],
            attached: ["-i", "-I", "-M"],
            required: ["-i"]
        )
        table.rules["install"] = .init(.operands(.destination()), values: ["-m", "-o", "-g"])
        table.rules["bash"] = .init(.text(option: "-c", options: .bash), values: ["-o"])
        table.rules["xcrun"] = .init(.command(), values: ["--toolchain", "--sdk"])
        table.rules["lane.sh"] = .init(.command())
        return table
    }

    private func writes(
        _ text: String,
        folders: Set<String> = [],
        files: [String: String] = [:],
        table: ISO.`9945`.Utility.Write.Table = .posix
    ) -> [String] {
        let program = ISO.`9945`.ShellCommandLanguage.Program(reading: text, options: .bash)
        return table.writes(of: program.expansions(folder: "/w", home: "/h"), home: "/h", reading: { files[$0.description] }, isFolder: { folders.contains($0.description) })
            .map { "\($0.manner) \($0.path.description)" }
    }

    @Suite
    struct `ISO.9945.Utility.Write Tests` {
        @Test func `the targets of redirections`() {
            #expect(
                writes("a > b 2> c >> d >| e <> f &> g &>> h >& i") == [
                    "created /w/b", "created /w/c", "appended /w/d", "created /w/e", "changed /w/f", "created /w/g", "appended /w/h", "created /w/i",
                ]
            )
            #expect(writes("a < b 2>&1 >&2 3>&- > /dev/null 2>/dev/stderr <<< x") == [])
        }

        @Test func `a caller that reads no file still gets the writes of a command that reads one`() {
            let program = ISO.`9945`.ShellCommandLanguage.Program(reading: "patch < change.diff; cat < a > b", options: .bash)
            let writes = ISO.`9945`.Utility.Write.Table.posix.writes(of: program.expansions(folder: "/w", home: "/h"), home: "/h") { _ in false }

            #expect(writes.map { "\($0.manner) \($0.path.description)" } == ["created /w/b"])
        }

        @Test func `a here-document into a file, whatever its body says`() {
            #expect(writes("cat > 'Sources/Shop SQL/Order.swift' <<'EOF'\nlet a = \"> b.swift\"\nEOF") == ["created \(order)"])
            #expect(writes("cat <<EOF >> \"Sources/Shop SQL/Order.swift\"\nbody\nEOF\necho done") == ["appended \(order)"])
        }

        @Test func `a variable, a change of folder and a loop`() {
            #expect(writes("cd Sources; F=\"Shop SQL/Order.swift\"; echo x > \"$F\"") == ["created \(order)"])
            #expect(writes("for f in a b; do echo x > \"$f.swift\"; done") == ["created /w/a.swift", "created /w/b.swift"])
        }

        @Test func `inside a substitution, after then and do`() {
            #expect(writes("echo \"$(a > b)\"") == ["created /w/b"])
            #expect(writes("if a; then tee b; fi; while c; do touch d; done") == ["created /w/b", "created /w/d"])
        }

        @Test func `cp writes its destination, and inside a folder`() {
            #expect(writes("cp /tmp/New.swift 'Sources/Shop SQL/'") == ["created /w/Sources/Shop SQL/New.swift"])
            #expect(writes("cp a b d", folders: ["/w/d"]) == ["created /w/d/a", "created /w/d/b"])
            #expect(writes("cp x/a d", folders: ["/w/d"]) == ["created /w/d/a"])
            #expect(writes("cp -p a b") == ["created /w/b"])
            #expect(writes("cp --help; cp a") == [])
        }

        @Test func `mv writes its destination and removes its sources`() {
            #expect(writes("mv /tmp/a ./") == ["created /w/a", "removed /tmp/a"])
            #expect(writes("mv --help") == [])
        }

        @Test func `tee writes and appends`() {
            #expect(writes("tee a b; tee -a c") == ["created /w/a", "created /w/b", "appended /w/c"])
            #expect(writes("a | tee") == [])
        }

        @Test func `touch, dd, ed and ex`() {
            #expect(writes("touch -r a b") == ["created /w/b"])
            #expect(writes("touch --help") == [])
            #expect(writes("dd if=/tmp/x of=Order.swift bs=1") == ["created /w/Order.swift"])
            #expect(writes("dd if=a of=/dev/null") == [])
            #expect(writes("ed -s -p '>' Order.swift; ex -c wq a") == ["changed /w/Order.swift", "changed /w/a"])
            #expect(writes("ed; ex -t tag") == [])
        }

        @Test func `ln, rm and unlink`() {
            #expect(writes("ln -s a b; ln -s /x/c") == ["created /w/b", "created /w/c"])
            #expect(writes("ln --help") == [])
            #expect(writes("rm -rf a -- -b; unlink c") == ["removed /w/a", "removed /w/-b", "removed /w/c"])
            #expect(writes("rm -f; unlink") == [])
        }

        @Test func `a command that only reads writes nothing`() {
            #expect(writes("cat 'Sources/Shop SQL/Order.swift' 2>/dev/null") == [])
            #expect(writes("grep -rn '> x.swift' Sources") == [])
            #expect(writes("git diff > /dev/null 2>&1; swift test 2>&1 | grep -i error") == [])
            #expect(writes("sed -n 1,20p Package.swift", table: extended) == [])
            #expect(writes("perl -MList::Util=first -ne 'print if /x/' Order.swift", table: extended) == [])
        }

        @Test func `the words that run another command are followed`() {
            for text in [
                "command tee a", "exec tee a", "time tee a", "nice -n 5 tee a", "nohup tee a", "timeout 60 tee a",
                "timeout -s KILL 60 tee a", "env -i -u X N=v tee a", "sh -c 'tee a'", "nice timeout 1 env tee a",
            ] {
                #expect(writes(text) == ["created /w/a"], "\(text)")
            }
            #expect(writes("command -v tee a; env N=v; timeout 60; sh a b; printf x | xargs rm") == [])
            #expect(writes("xargs -I {} cp {} d/ < list").count == 1)
            #expect(writes("sh -c 'cat a'; time cat a; xargs cat") == [])
            #expect(writes("sh -c 'cd s && echo x > a'; echo y > b") == ["created /w/s/a", "created /w/b"])
            #expect(writes("timeout 1 cp a b > log") == ["created /w/log", "created /w/b"])
        }

        @Test func `a caller adds utilities POSIX does not define`() {
            #expect(writes("sed -i '' 's/a/b/' 'Sources/Shop SQL/Order.swift' && swift build 2>&1 | tail -3", table: extended) == ["changed \(order)"])
            #expect(writes("sed -Ei -e s/a/b/ x", table: extended) == ["changed /w/x"])
            #expect(writes("sed --in-place=.bak s/a/b/ x", table: extended) == ["changed /w/x"])
            #expect(writes(#"perl -pi -e 's/a/b/' Sources/Shop\ SQL/Order.swift"#, table: extended) == ["changed \(order)"])
            #expect(writes("install -m 644 /tmp/x Order.swift", table: extended) == ["created /w/Order.swift"])
            #expect(writes("bash -lc \"echo x > Sources/A.swift\"", table: extended) == ["created /w/Sources/A.swift"])
            #expect(writes("xcrun --toolchain swift tee a; /x/lane.sh tee b", table: extended) == ["created /w/a", "created /w/b"])
        }

        @Test(
            arguments: [
                ("patch -p1", ["changed /w/s/A.swift"]), ("patch -p 0", ["changed /w/b/s/A.swift"]), ("patch", ["changed /w/A.swift"]),
                ("patch -p3", []), ("patch -p x", []), ("patch -p -1", []),
                ("patch -d d -p1", ["changed /w/d/s/A.swift"]), ("patch --directory=/d --strip=1", ["changed /d/s/A.swift"]),
                ("patch -p1 -o out", ["created /w/out"]), ("patch -d d -o out", ["created /w/d/out"]),
                ("patch x/B.swift", ["changed /w/x/B.swift"]), ("patch -d d x/B.swift", ["changed /w/d/x/B.swift"]),
                ("patch -b -p1", ["changed /w/s/A.swift", "created /w/s/A.swift.orig"]),
                ("patch -D X -r rejected -p1", ["changed /w/s/A.swift"]), ("patch -d \"$U\" -p1", ["changed $U/s/A.swift"]),
            ] as [(String, [String])]
        )
        func `patch writes the files its input names`(command: String, written: [String]) {
            #expect(writes("\(command) <<'E'\n--- a/s/A.swift\tx\n+++ b/s/A.swift\ty\n@@ -1 +1 @@\n-a\n+b\nE") == written)
        }

        @Test func `patch creates, removes and reverses, and names a file once`() {
            let new = "--- /dev/null\n+++ b/A.swift\n"
            #expect(writes("patch <<'E'\n\(new)E") == ["created /w/A.swift"])
            #expect(writes("patch -R <<'E'\n\(new)E") == ["removed /w/A.swift"])
            #expect(writes("patch <<'E'\n--- a/A.swift\n+++ /dev/null\nE") == ["removed /w/A.swift"])
            #expect(writes("patch -b <<'E'\n\(new)E") == ["created /w/A.swift"])
            #expect(writes("patch <<'E'\n\(new)\(new)E") == ["created /w/A.swift"])
            #expect(writes("patch <<'E'\n--- /dev/null\n+++ /dev/null\nE") == [])
        }

        @Test func `patch reads a context difference and an index line`() {
            let context = "*** a/A.c\tx\n--- b/A.c\ty\n***************\n*** 1,0 ****\n--- 1,2 ----\n+ a\n"
            #expect(writes("patch -p1 <<'E'\n\(context)E") == ["changed /w/A.c"])
            #expect(writes("patch -p0 <<'E'\nIndex: s/A.c\n1c1\nIndex: s/B.c\n2d1\nE") == ["changed /w/s/A.c", "changed /w/s/B.c"])
            #expect(writes("patch -p0 <<'E'\nIndex: s/A.c\n--- A.c\n+++ A.c\nE") == ["changed /w/A.c"])
        }

        @Test func `the first component of an absolute name is its slash`() {
            let patch = "--- /s/A.c\n+++ /s/A.c\nE"
            #expect(writes("patch -p0 <<'E'\n\(patch)") == ["changed /s/A.c"])
            #expect(writes("patch -p1 <<'E'\n\(patch)") == ["changed /w/s/A.c"])
            #expect(writes("patch -p2 <<'E'\n\(patch)") == ["changed /w/A.c"])
        }

        @Test func `the input of patch comes from a file, a string or the command around it`() {
            let files = ["/w/a.patch": "--- A.c\n+++ A.c\n", "/w/d/b.patch": "--- B.c\n+++ B.c\n"]
            #expect(writes("patch < a.patch", files: files) == ["changed /w/A.c"])
            #expect(writes("patch -i a.patch; patch -d d -i b.patch", files: files) == ["changed /w/A.c", "changed /w/d/B.c"])
            #expect(writes("patch -i none; patch < none; patch; patch -i \"$U\"", files: files) == [])
            #expect(writes("sh -c patch < a.patch", files: files) == ["changed /w/A.c"])
            #expect(writes("patch <<< 'Index: A.c'") == ["changed /w/A.c"])
            let program = ISO.`9945`.ShellCommandLanguage.Program(reading: "patch")
            let found = ISO.`9945`.Utility.Write.Table.posix.writes(
                of: program.expansions(folder: "/w", home: "/h"),
                home: "/h",
                input: "Index: A.c"
            ) { _ in false }
            #expect(found.map(\.path.description) == ["/w/A.c"])
        }

        @Test func `a path that is not known is kept as written`() {
            let program = ISO.`9945`.ShellCommandLanguage.Program(reading: "echo x > \"$U/a\"")
            let found = ISO.`9945`.Utility.Write.Table.posix.writes(
                of: program.expansions(folder: "/w", home: "/h"),
                home: "/h"
            ) { _ in false }
            #expect(found.map(\.path.description) == ["$U/a"])
            #expect(found.map(\.isLiteral) == [false])
        }

        @Test func `the number of operands to skip may pass the operands`() {
            var table = ISO.`9945`.Utility.Write.Table.posix
            table.rules["skip"] = .init(.command(skipping: .max))
            #expect(writes("skip tee a", table: table) == [])
        }

        @Test func `a slash at the end of a name is no part of it`() {
            #expect(writes("cp x/ d/") == ["created /w/d/x"])
            #expect(writes("ln -s /x/c//; ln /") == ["created /w/c"])
        }

        @Test func `a target that is no file writes nothing`() {
            #expect(writes("cp a /dev/null; a > ''; a > 'b\0c'; a > /dev/fd/3") == [])
        }

        @Test func `a value joined to its letter is taken with it`() {
            #expect(writes("nice -n5 tee a; touch -ct 0101 b") == ["created /w/a", "created /w/b"])
        }

        @Test func `a value after an equals sign names what is replaced`() {
            var table = ISO.`9945`.Utility.Write.Table.posix
            table.rules["each"] = .init(.command(replacing: "--replace"))
            #expect(writes("each --replace=@ tee a@b", table: table) == ["created a@b"])
            #expect(writes("each --replace tee a@b", table: table) == ["created /w/a@b"])
            #expect(writes("each --replace= tee a@b", table: table) == ["created /w/a@b"])
        }

        @Test func `a shell without a text still has its redirections`() {
            #expect(writes("sh a > b") == ["created /w/b"])
        }

        @Test func `the text of sh is read to a depth of three`() {
            #expect(writes(#"sh -c "sh -c \"sh -c 'tee a'\"""#) == ["created /w/a"])
            #expect(writes(#"sh -c "sh -c \"sh -c \\\"sh -c 'tee a'\\\"\"""#) == [])
        }
    }
#endif
