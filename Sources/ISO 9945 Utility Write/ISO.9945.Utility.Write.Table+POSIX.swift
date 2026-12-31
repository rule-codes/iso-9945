#if ShellCommandLanguage && !os(Windows)
    extension ISO.`9945`.Utility.Write.Table {

        public static var posix: Self {
            let editor = ISO.`9945`.Utility.Write.Rule(.operands(.every(.changed)), values: ["-p", "-c", "-t", "-w"])
            let removal = ISO.`9945`.Utility.Write.Rule(.operands(.every(.removed)))
            let shell = ISO.`9945`.Utility.Write.Rule(.text(option: "-c"), values: ["-o"])
            return .init(rules: [
                "cp": .init(.operands(.destination())),
                "mv": .init(.operands(.destination(removingSources: true))),
                "ln": .init(.operands(.destination(linking: true))),
                "rm": removal,
                "unlink": removal,
                "tee": .init(.operands(.every(.created, appending: ["-a"]))),
                "touch": .init(.operands(.every(.created)), values: ["-d", "-r", "-t"]),
                "dd": .init(.operands(.prefixed("of=", .created))),
                "ed": editor,
                "ex": editor,
                "patch": .init(
                    .operands(.patched),
                    values: ["-D", "-d", "-i", "-o", "-p", "-r", "--directory", "--input", "--output", "--strip"]
                ),
                "command": .init(.command(), inert: ["-v", "-V"]),
                "exec": .init(.command(), values: ["-a"]),
                "time": .init(.command()),
                "nohup": .init(.command()),
                "nice": .init(.command(), values: ["-n"]),
                "timeout": .init(.command(skipping: 1), values: ["-k", "-s", "--kill-after", "--signal"]),
                "env": .init(.command(assignments: true), values: ["-u", "--unset"]),
                "xargs": .init(
                    .command(replacing: "-I"),
                    values: ["-E", "-I", "-L", "-n", "-s", "-P", "-d"]
                ),
                "sh": shell,
            ])
        }
    }
#endif
