#if UtilitySyntax
    extension ISO.`9945`.UtilitySyntax.Token {

        @frozen public enum Kind: Hashable, Equatable {

            case shortFlag(Swift::Character)

            case shortValue(Swift::String)

            case shortCluster(Swift::String)

            case operand(Swift::String)

            case endOfOptions
        }
    }
#endif
