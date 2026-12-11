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

    extension ISO.`9945`.Loader.Library {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public static func open(
            path: UnsafePointer<CChar>?,
            options: Options = .now
        ) throws(Loader.Error) -> Handle {

            _ = unsafe dlerror()

            guard let handle = unsafe dlopen(path, Int32(options)) else {
                throw .open(ISO.`9945`.Loader.Error.captureError())
            }
            return unsafe Handle(rawValue: handle)
        }

        @unsafe
        public static func close(_ handle: Handle) throws(Loader.Error) {

            _ = unsafe dlerror()

            guard unsafe dlclose(UnsafeMutableRawPointer(handle)) == 0 else {
                throw .close(ISO.`9945`.Loader.Error.captureError())
            }
        }
    }

    extension UnsafeMutableRawPointer {

        @unsafe
        init(_ handle: Loader.Library.Handle) {
            unsafe self = unsafe handle.rawValue
        }
    }
#endif
