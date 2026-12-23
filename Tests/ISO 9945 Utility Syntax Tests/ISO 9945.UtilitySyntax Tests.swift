#if UtilitySyntax
    import Testing

    @testable import ISO_9945_Utility_Syntax_Test_Support

    enum `ISO.9945.UtilitySyntax Tests` {}

    extension `ISO.9945.UtilitySyntax Tests` {
        @Suite
        struct Test {
            @Suite
            struct Unit {
                @Test
                func `namespace is reachable`() {

                    let _: ISO.`9945`.UtilitySyntax.Token.Kind = .endOfOptions
                }
            }

            @Suite
            struct `Edge Case` {}

            @Suite
            struct Integration {}
        }
    }
#endif
