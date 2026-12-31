#if Coder
    public import ISO_9945
    public import ISO_9945_Utility

    extension ISO.`9945`.Utility.Name.Coder {

        public enum Error: Swift::Error, Equatable {
            case absent
            case invalid(ISO.`9945`.Utility.Name.Error)
        }
    }

    extension ISO.`9945`.Utility.Name.Coder.Error: Swift.Hashable {}
#endif
