#if Coder
    public import Coder
    public import ISO_9945_Core
    public import ISO_9945_Utility

    extension ISO.`9945`.Utility.Invocation {

        public static var coder: ISO.`9945`.Utility.Invocation.Coder {
            .init()
        }
    }
#endif
