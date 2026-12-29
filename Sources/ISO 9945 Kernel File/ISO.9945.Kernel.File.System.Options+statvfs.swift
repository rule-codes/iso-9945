#if File
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.System.Options {

        public static let readOnly = Self(rawValue: UInt64(truncatingIfNeeded: ST_RDONLY))

        public static let noSetUserID = Self(rawValue: UInt64(truncatingIfNeeded: ST_NOSUID))
    }
#endif
