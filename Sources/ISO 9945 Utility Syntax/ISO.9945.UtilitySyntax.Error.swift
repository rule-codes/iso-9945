#if UtilitySyntax
    extension ISO.`9945`.UtilitySyntax {

        @frozen public enum Error: Swift::Error, Hashable, Equatable {

            case invalidShortFlagCharacter(
                found: Swift::Character,
                argvIndex: Swift::Int,
                byteOffset: Swift::Int
            )

            case leadingDashWithoutFlag(argvIndex: Swift::Int)

            case emptyArgvElement(argvIndex: Swift::Int)

            case offsetOverflow(argvIndex: Swift::Int)
        }
    }
#endif
