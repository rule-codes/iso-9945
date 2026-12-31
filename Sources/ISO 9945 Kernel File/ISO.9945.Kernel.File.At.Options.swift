#if File
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.File.At {

        public struct Options: OptionSet, Sendable {

            public let rawValue: Int32

            @inlinable
            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension ISO.`9945`.Kernel.File.At.Options {

        public static let noFollow = Self(rawValue: Int32(AT_SYMLINK_NOFOLLOW))

        public static let symlinkFollow = Self(rawValue: Int32(AT_SYMLINK_FOLLOW))

        public static let removeDirectory = Self(rawValue: Int32(AT_REMOVEDIR))
    }

    extension ISO.`9945`.Kernel.File.At.Options: Swift.Hashable {}
#endif
