#if Coder
    public import ISO_9945
    public import ISO_9945_Utility

    extension ISO.`9945`.Utility.Option.Coder {

        public enum Error: Swift::Error, Equatable {
            case absent
            case invalid(ISO.`9945`.Utility.Option.Error)
            case missingArgument(Character)
            case unexpectedArgument(Character)
        }
    }

    extension ISO.`9945`.Utility.Option.Coder.Error: Swift.Hashable {}
#endif
