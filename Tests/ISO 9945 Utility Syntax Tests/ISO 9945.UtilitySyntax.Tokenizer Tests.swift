#if UtilitySyntax
    import Testing

    @testable import ISO_9945_Utility_Syntax
    import ISO_9945_Utility_Syntax_Test_Support

    enum `ISO.9945.UtilitySyntax.Tokenizer Tests` {}

    extension `ISO.9945.UtilitySyntax.Tokenizer Tests` {
        @Suite
        struct Test {
            @Suite
            struct Unit {

                @Test
                func `single short flag`() throws {
                    var argv: [String] = ["-f"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(tokens.map(\.kind) == [.shortFlag("f")])
                    #expect(argv.isEmpty)
                }

                @Test
                func `short flag with concatenated value`() throws {
                    var argv: [String] = ["-fvalue"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(
                        tokens.map(\.kind) == [
                            .shortFlag("f"),
                            .shortValue("value"),
                        ]
                    )
                }

                @Test
                func `cluster shaped default`() throws {
                    var argv: [String] = ["-abc"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)

                    #expect(
                        tokens.map(\.kind) == [
                            .shortFlag("a"),
                            .shortValue("bc"),
                        ]
                    )
                }

                @Test
                func `end of options`() throws {
                    var argv: [String] = ["--", "value"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(
                        tokens.map(\.kind) == [
                            .endOfOptions,
                            .operand("value"),
                        ]
                    )
                }

                @Test
                func `operand only`() throws {
                    var argv: [String] = ["hello"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(tokens.map(\.kind) == [.operand("hello")])
                }

                @Test
                func `bare dash is operand`() throws {
                    var argv: [String] = ["-"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(tokens.map(\.kind) == [.operand("-")])
                }

                @Test
                func `empty argv`() throws {
                    var argv: [String] = []
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(tokens.isEmpty)
                }

                @Test
                func `multiple separate short flags`() throws {
                    var argv: [String] = ["-f", "-v", "-z"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(
                        tokens.map(\.kind) == [
                            .shortFlag("f"),
                            .shortFlag("v"),
                            .shortFlag("z"),
                        ]
                    )
                }

                @Test
                func `mixed sequence`() throws {
                    var argv: [String] = ["-f", "value", "--", "operand"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(
                        tokens.map(\.kind) == [
                            .shortFlag("f"),
                            .operand("value"),
                            .endOfOptions,
                            .operand("operand"),
                        ]
                    )
                }
            }

            @Suite
            struct `Edge Case` {

                @Test
                func `non alphanumeric short flag`() throws {
                    var argv: [String] = ["-!"]
                    do throws(ISO.`9945`.UtilitySyntax.Error) {
                        _ = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                        Issue.record("Expected throw")
                    } catch let error {
                        switch error {
                        case .invalidShortFlagCharacter(let found, let argvIndex, let byteOffset):
                            #expect(found == "!")
                            #expect(argvIndex == 0)
                            #expect(byteOffset == 1)

                        case .leadingDashWithoutFlag, .emptyArgvElement, .offsetOverflow:
                            Issue.record("Wrong error case: \(error)")
                        }
                    }
                }

                @Test
                func `an offset past the largest position is an error`() throws {
                    let last = try ISO.`9945`.UtilitySyntax.Tokenizer.range(from: .max - 2, count: 2, argvIndex: 3)
                    #expect(last.count == 2)
                    #expect(throws: ISO.`9945`.UtilitySyntax.Error.offsetOverflow(argvIndex: 3)) {
                        try ISO.`9945`.UtilitySyntax.Tokenizer.range(from: .max - 1, count: 2, argvIndex: 3)
                    }
                }

                @Test
                func `an error names the element it stopped at`() {
                    var argv: [String] = ["a", "-b", "-?"]
                    #expect(
                        throws: ISO.`9945`.UtilitySyntax.Error.invalidShortFlagCharacter(found: "?", argvIndex: 2, byteOffset: 1)
                    ) {
                        try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    }
                }
            }

            @Suite
            struct Integration {

                @Test
                func `a token covers the bytes of its part of the arguments`() throws {
                    var argv: [String] = ["é", "-fvalue", "-v", "--", "-x"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(tokens.map(\.range.description) == ["0..<2", "3..<4", "4..<9", "10..<11", "11..<13", "13..<15"])
                }

                @Test
                func `token ranges are monotonic`() throws {
                    var argv: [String] = ["-f", "value", "--", "operand"]
                    let tokens = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)

                    var lastStart: Text.Position? = nil
                    for token in tokens {
                        if let last = lastStart {
                            #expect(token.range.start >= last)
                        }
                        lastStart = token.range.start
                    }
                }

                @Test
                func `input consumed fully`() throws {
                    var argv: [String] = ["-f", "operand"]
                    _ = try ISO.`9945`.UtilitySyntax.Tokenizer().parse(&argv)
                    #expect(argv.isEmpty)
                }
            }
        }
    }

    enum `ISO.9945.UtilitySyntax.Guideline Tests` {}

    extension `ISO.9945.UtilitySyntax.Guideline Tests` {
        @Suite
        struct Test {
            @Suite
            struct Unit {
                @Test
                func `g3 accepts alphanumeric`() {
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G3.isValid("a"))
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G3.isValid("Z"))
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G3.isValid("5"))
                }

                @Test
                func `g4 option shape`() {
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G4.isOptionShaped("-f"))
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G4.isOptionShaped("-fvalue"))
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G4.isOptionShaped("-abc"))

                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G4.isOptionShaped("-"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G4.isOptionShaped("--"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G4.isOptionShaped("operand"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G4.isOptionShaped(""))
                }

                @Test
                func `g5 cluster validation`() {
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G5.isValidCluster("abc"))
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G5.isValidCluster("xvf"))
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G5.isValidCluster("a"))

                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G5.isValidCluster(""))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G5.isValidCluster("a!b"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G5.isValidCluster("a-b"))
                }

                @Test
                func `g10 end of options`() {
                    #expect(ISO.`9945`.UtilitySyntax.Guideline.G10.isEndOfOptions("--"))

                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G10.isEndOfOptions("-"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G10.isEndOfOptions("---"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G10.isEndOfOptions("--foo"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G10.isEndOfOptions(""))
                }

                @Test
                func `all guideline descriptions exist`() {
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G1.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G2.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G3.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G4.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G5.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G6.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G7.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G8.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G9.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G10.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G11.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G12.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G13.description.isEmpty)
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G14.description.isEmpty)
                }
            }

            @Suite
            struct `Edge Case` {
                @Test
                func `g3 rejects invalid`() {
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G3.isValid("!"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G3.isValid("-"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G3.isValid("ø"))
                    #expect(!ISO.`9945`.UtilitySyntax.Guideline.G3.isValid(" "))
                }
            }

            @Suite
            struct Integration {}
        }
    }

    enum `ISO.9945.UtilitySyntax.Token Tests` {}

    extension `ISO.9945.UtilitySyntax.Token Tests` {
        @Suite
        struct Test {
            @Suite
            struct Unit {
                @Test
                func `fixture helper round trips`() {
                    let a = ISO.`9945`.UtilitySyntax.Token.fixture(.shortFlag("f"))
                    let b = ISO.`9945`.UtilitySyntax.Token.fixture(.shortFlag("f"))
                    #expect(a == b)
                }

                @Test
                func `short flags per character`() {
                    let a = ISO.`9945`.UtilitySyntax.Token.fixture(.shortFlag("f"))
                    let b = ISO.`9945`.UtilitySyntax.Token.fixture(.shortFlag("g"))
                    #expect(a != b)
                }
            }

            @Suite
            struct `Edge Case` {}

            @Suite
            struct Integration {}
        }
    }
#endif
