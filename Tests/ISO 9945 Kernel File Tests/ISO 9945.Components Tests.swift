#if File
    import ISO_9945_Kernel_Test_Support
    import Path
    import Testing

    @Suite
    struct `ISO 9945.Components Tests` {
        static let paths: [Swift::String] = {
            var all: [Swift::String] = [""]
            var last = all
            for _ in 0..<4 {
                last = last.flatMap { text in ["a", "b", "/"].map { text + $0 } }
                all += last
            }
            return Array(all.dropFirst())
        }()

        static func names(_ text: Swift::String) -> [Swift::String] {
            text.split(separator: "/").map { Swift::String($0) }
        }

        @Test
        func `a path has the names between its separators, from both ends`() throws {
            for text in Self.paths {
                let path = try Path(text)
                let names = Self.names(text)
                #expect(path.components.map(\.string) == names)
                #expect(path.components.reversed().map(\.string) == names.reversed())
                #expect(path.lastComponent?.string == names.last)
            }
        }

        @Test
        func `a path starts with another when both are absolute or not and its names do`() throws {
            for text in Self.paths {
                let path = try Path(text)
                let names = Self.names(text)
                for base in Self.paths {
                    let other = try Path(base)
                    let theirs = Self.names(base)
                    let starts = path.isAbsolute == other.isAbsolute && names.starts(with: theirs)
                    guard path.hasPrefix(other) == starts else {
                        Issue.record("\(text) has the prefix \(base): \(!starts)")
                        continue
                    }
                    let rest = path.relative(to: other).map { Self.names($0.string) }
                    let left = Array(names.dropFirst(theirs.count))
                    guard rest == (starts ? (left.isEmpty ? ["."] : left) : nil) else {
                        Issue.record("\(text) relative to \(base): \(rest as Any)")
                        continue
                    }
                }
            }
        }

        @Test
        func `a filename is appended with exactly one separator`() throws {
            let name = try ISO.`9945`.Filename("b")
            #expect(("a" as Path).appending(name) == "a/b")
            #expect(("a/" as Path).appending(name) == "a/b")
        }

        @Test
        func `a component stands at a position of the path`() async {
            await #expect(processExitsWith: .success) {
                #expect(ISO.`9945`.Components("a/b")[2].string == "b")
            }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b")[3] }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b")[1] }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b")[-1] }
        }

        @Test
        func `the next component is asked from a position of the path`() async {
            await #expect(processExitsWith: .success) {
                #expect(ISO.`9945`.Components("a/b").index(after: 0) == 2)
                #expect(ISO.`9945`.Components("a/b").index(after: 2) == 3)
            }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b").index(after: 3) }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b").index(after: 1) }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b").index(after: -1) }
        }

        @Test
        func `the previous component is asked from past the start of the path`() async {
            await #expect(processExitsWith: .success) {
                #expect(ISO.`9945`.Components("a/b").index(before: 3) == 2)
                #expect(ISO.`9945`.Components("a/b").index(before: 1) == 0)
            }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b").index(before: 0) }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b").index(before: 4) }
            await #expect(processExitsWith: .failure) { _ = ISO.`9945`.Components("a/b").index(before: .min) }
        }

        @Test
        func `an unchecked filename takes any text, and a checked one refuses it`() {
            #expect(ISO.`9945`.Filename(unchecked: "").count == 0)
            #expect(ISO.`9945`.Filename(unchecked: "a\0b").count == 3)
            #expect(throws: ISO.`9945`.Filename.Error.containsInteriorNUL) { try ISO.`9945`.Filename("a\0b") }
            #expect(throws: ISO.`9945`.Filename.Error.containsControlCharacters) { try ISO.`9945`.Filename("a\u{7F}") }
            #expect(throws: ISO.`9945`.Filename.Error.containsControlCharacters) { try ISO.`9945`.Filename("a\u{1F}") }
            #expect(throws: Never.self) { try ISO.`9945`.Filename("a b") }
        }
    }
#endif
