#if UtilitySyntax
    public import Text

    extension ISO.`9945`.UtilitySyntax {

        @frozen public struct Token: Hashable, Equatable {

            public let kind: ISO.`9945`.UtilitySyntax.Token.Kind

            public let range: Text.Range

            @inlinable
            public init(kind: ISO.`9945`.UtilitySyntax.Token.Kind, range: Text.Range) {
                self.kind = kind
                self.range = range
            }
        }
    }
#endif
