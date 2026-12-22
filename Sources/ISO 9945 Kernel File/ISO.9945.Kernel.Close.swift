#if File
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Close {

        internal static func close(_ fd: Int32) -> Int32 {
            return ISO_9945_C_Library.close(fd)
        }
    }
#endif
