#if LoaderVocabulary
    public import ISO_9945
    public import Loader_Vocabulary

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    #if canImport(Darwin) || canImport(Glibc) || canImport(Musl)

        extension ISO.`9945`.Loader.Library {

            public struct Options: OptionSet, Sendable, Hashable {
                public let rawValue: Int32

                @inlinable
                public init(rawValue: Int32) {
                    self.rawValue = rawValue
                }
            }
        }

        extension ISO.`9945`.Loader.Library.Options {

            public static let lazy = Self(rawValue: RTLD_LAZY)

            public static let now = Self(rawValue: RTLD_NOW)

            public static let local = Self(rawValue: RTLD_LOCAL)

            public static let global = Self(rawValue: RTLD_GLOBAL)
        }

        extension Int32 {

            /// The C value `options` stands for.
            @inlinable
            public init(_ options: ISO.`9945`.Loader.Library.Options) {
                self = options.rawValue
            }
        }

    #endif
#endif
