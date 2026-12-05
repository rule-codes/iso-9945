#if Coder
    internal import Coder
    public import ISO_9945
    public import ISO_9945_Utility

    extension ISO.`9945`.Utility.Operand {

        public static var coder: ISO.`9945`.Utility.Operand.Coder {
            .init()
        }
    }
#endif
