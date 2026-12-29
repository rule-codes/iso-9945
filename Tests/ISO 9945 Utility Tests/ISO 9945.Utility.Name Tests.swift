import ISO_9945
import ISO_9945_Utility
import Testing

enum `ISO.9945.Utility.Name Tests` {}

extension `ISO.9945.Utility.Name Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Utility.Name Tests`.Test.Unit {

    @Test
    func `a utility name of lowercase letters and digits is accepted`() throws {
        let name = try ISO.`9945`.Utility.Name("counter")

        #expect(name.rawValue == "counter")
        #expect(name.description == "counter")
    }

    @Test
    func `digits are part of the portable utility name set`() throws {
        let name = try ISO.`9945`.Utility.Name("m4")

        #expect(name.rawValue == "m4")
    }
}

extension `ISO.9945.Utility.Name Tests`.Test.`Edge Case` {

    @Test
    func `a one character utility name violates the length guideline`() {
        #expect(throws: ISO.`9945`.Utility.Name.Error.invalidLength(1)) {
            try ISO.`9945`.Utility.Name("c")
        }
    }

    @Test
    func `a ten character utility name violates the length guideline`() {
        #expect(throws: ISO.`9945`.Utility.Name.Error.invalidLength(10)) {
            try ISO.`9945`.Utility.Name("increments")
        }
    }

    @Test
    func `an uppercase letter is outside the portable utility name set`() {
        #expect(throws: ISO.`9945`.Utility.Name.Error.invalidCharacter("C")) {
            try ISO.`9945`.Utility.Name("Counter")
        }
    }

    @Test
    func `a letter outside ASCII is outside the portable utility name set`() {
        #expect(throws: ISO.`9945`.Utility.Name.Error.invalidCharacter("é")) {
            try ISO.`9945`.Utility.Name("caf\u{E9}")
        }
    }

    @Test
    func `a hyphen is outside the portable utility name set`() {
        #expect(throws: ISO.`9945`.Utility.Name.Error.invalidCharacter("-")) {
            try ISO.`9945`.Utility.Name("my-tool")
        }
    }
}

extension `ISO.9945.Utility.Name Tests`.Test.`Edge Case` {

    @Test
    func `the unchecked initializer keeps a name the checked one refuses`() {
        #expect(ISO.`9945`.Utility.Name(unchecked: "a").rawValue == "a")
        #expect(throws: ISO.`9945`.Utility.Name.Error.self) { try ISO.`9945`.Utility.Name("a") }
    }
}
