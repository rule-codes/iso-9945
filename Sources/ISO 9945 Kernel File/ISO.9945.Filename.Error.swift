#if File
    internal import Binary

    extension ISO.`9945`.Filename {
        public enum Error: Swift::Error, Equatable {

            case empty

            case containsPathSeparator

            case containsControlCharacters

            case containsInteriorNUL

            case invalidUTF8
        }
    }
#endif
