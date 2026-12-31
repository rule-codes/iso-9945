#if Coder
    public import ISO_9945
    public import ISO_9945_Utility

    extension ISO.`9945`.Utility.Invocation.Coder {

        public enum Error: Swift::Error, Equatable {
            case name(ISO.`9945`.Utility.Name.Coder.Error)
            case option(ISO.`9945`.Utility.Option.Coder.Error)
            case operand(ISO.`9945`.Utility.Operand.Coder.Error)
        }
    }

    extension ISO.`9945`.Utility.Invocation.Coder.Error: Swift.Hashable {}
#endif
