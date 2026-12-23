#if UtilitySyntax
    extension ISO.`9945`.UtilitySyntax.Guideline {

        @frozen public enum G13 {}
    }

    extension ISO.`9945`.UtilitySyntax.Guideline.G13 {

        public static let description: Swift::String =
            "For utilities that use operands to represent files to be opened for either reading or writing, the '-' operand should be used to mean only standard input (or standard output when it is clear from context that an output file is being specified) or a file named '-'."
    }
#endif
