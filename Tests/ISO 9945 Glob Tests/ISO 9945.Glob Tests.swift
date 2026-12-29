import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

@testable import ISO_9945_Glob

enum `ISO.9945.Glob.Fnmatch Tests` {}

extension `ISO.9945.Glob.Fnmatch Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Glob.Fnmatch Tests`.Test.Unit {
    @Testing.Test
    func `star wildcard matches suffix`() throws {
        let matched = try Path.scope("*.swift", "file.swift") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(matched)
    }

    @Testing.Test
    func `star wildcard rejects non-matching suffix`() throws {
        let matched = try Path.scope("*.swift", "file.rs") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `question mark matches single character`() throws {
        let matched = try Path.scope("file.?", "file.c") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(matched)
    }

    @Testing.Test
    func `question mark rejects multi-character`() throws {
        let matched = try Path.scope("file.?", "file.rs") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `character class matches member`() throws {
        let matched = try Path.scope("[abc]", "a") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(matched)
    }

    @Testing.Test
    func `character class rejects non-member`() throws {
        let matched = try Path.scope("[abc]", "d") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `negated class matches non-member`() throws {
        let matched = try Path.scope("[!abc]", "d") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(matched)
    }

    @Testing.Test
    func `negated class rejects member`() throws {
        let matched = try Path.scope("[!abc]", "a") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `casefold matches different case`() throws {
        let matched = try Path.scope("*.SWIFT", "file.swift") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name, options: .casefold)
        }
        #expect(matched)
    }

    @Testing.Test
    func `without casefold rejects different case`() throws {
        let matched = try Path.scope("*.SWIFT", "file.swift") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `exact literal matches`() throws {
        let matched = try Path.scope("hello.txt", "hello.txt") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(matched)
    }

    @Testing.Test
    func `exact literal rejects different name`() throws {
        let matched = try Path.scope("hello.txt", "other.txt") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `star matches empty prefix`() throws {
        let matched = try Path.scope("*.txt", ".txt") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(matched)
    }
}

extension `ISO.9945.Glob.Fnmatch Tests`.Test.`Edge Case` {
    @Testing.Test
    func `period flag prevents star from matching leading dot`() throws {
        let matched = try Path.scope("*", ".hidden") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name, options: .period)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `period flag allows literal dot match`() throws {
        let matched = try Path.scope(".*", ".hidden") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name, options: .period)
        }
        #expect(matched)
    }

    @Testing.Test
    func `pathname flag prevents star from matching slash`() throws {
        let matched = try Path.scope("*", "a/b") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name, options: .pathname)
        }
        #expect(!matched)
    }

    @Testing.Test
    func `without pathname star matches slash`() throws {
        let matched = try Path.scope("*", "a/b") { pattern, name in
            try ISO.`9945`.Glob.fnmatch(pattern: pattern, name: name)
        }
        #expect(matched)
    }
}

enum `ISO.9945.Glob.Expand Tests` {}

extension `ISO.9945.Glob.Expand Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `ISO.9945.Glob.Expand Tests`.Test.Unit {
    @Testing.Test
    func `non-existent pattern throws noMatch`() throws {
        do throws(Path.String.Error<ISO.`9945`.Glob.Expand.Error>) {
            _ = try Path.scope("/tmp/iso9945-glob-test-nonexistent-dir-*") {
                pattern throws(ISO.`9945`.Glob.Expand.Error) in
                try ISO.`9945`.Glob.expand(pattern: pattern)
            }
            Issue.record("Expected noMatch error")
        } catch  where error.body == .noMatch {

        }
    }
}

extension `ISO.9945.Glob.Expand Tests`.Test.Unit {
    @Testing.Test
    func `POSIX.1-2024 glob GLOB_NOCHECK returns the pattern when nothing matches`() throws {
        let pattern = "/nonexistent-iso-9945-glob/*.none"
        let paths = try Path.scope(pattern) { pattern in
            try ISO.`9945`.Glob.expand(pattern: pattern, options: .nocheck)
        }
        #expect(paths == [pattern])
    }

    @Testing.Test
    func `POSIX.1-2024 glob GLOB_MARK appends a slash to matched directories`() throws {
        let marked = try Path.scope("/us[r]") { pattern in
            try ISO.`9945`.Glob.expand(pattern: pattern, options: .mark)
        }
        #expect(marked == ["/usr/"])
    }
}

extension `ISO.9945.Glob.Expand Tests`.Test.Unit {

    @Testing.Test(arguments: [1 << 9, 1 << 14, -1] as [Int32])
    func `a flag that the options do not name is refused`(flag: Int32) throws {
        do throws(Path.String.Error<ISO.`9945`.Glob.Expand.Error>) {
            _ = try Path.scope("/us[r]") { pattern throws(ISO.`9945`.Glob.Expand.Error) in
                try ISO.`9945`.Glob.expand(pattern: pattern, options: .init(rawValue: flag))
            }
            Issue.record("Expected the flag to be refused")
        } catch {
            #expect(error.body == .unrecognized(code: flag))
        }
    }

    @Testing.Test
    func `every option can be asked at once`() throws {
        let paths = try Path.scope("/us[r]") { pattern in
            try ISO.`9945`.Glob.expand(pattern: pattern, options: [.err, .mark, .nosort, .nocheck, .noescape])
        }
        #expect(paths == ["/usr/"])
    }
}

extension `ISO.9945.Glob.Expand Tests`.Test.Unit {

    @Testing.Test
    func `each result of glob has its error`() {
        #if canImport(Darwin)
            let known: [Int32] = [-1, -2, -3]
        #else
            let known: [Int32] = [1, 2, 3]
        #endif
        #expect(known.map { ISO.`9945`.Glob.Expand.Error($0) } == [.noSpace, .aborted, .noMatch])
        #expect(ISO.`9945`.Glob.Expand.Error(77) == .unrecognized(code: 77))
    }
}

extension `ISO.9945.Glob.Fnmatch Tests`.Test.Unit {

    @Testing.Test
    func `a result of fnmatch that is no answer is an error`() throws {
        #expect(try ISO.`9945`.Glob.Fnmatch.isMatch(0))
        #expect(try !ISO.`9945`.Glob.Fnmatch.isMatch(1))
        #expect(throws: ISO.`9945`.Glob.Fnmatch.Error.failed(code: -1)) {
            try ISO.`9945`.Glob.Fnmatch.isMatch(-1)
        }
    }
}
