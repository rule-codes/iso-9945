#if Loader
    public import ISO_9945
    public import Loader

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Loader.Library {

        @unsafe
        public static func open(
            path: UnsafePointer<CChar>?,
            options: Options = .now
        ) throws(Loader.Error) -> Handle {

            ISO.`9945`.Loader.Error.clear()

            guard let handle = unsafe dlopen(path, Int32(options)) else {
                throw .open(ISO.`9945`.Loader.Error.captureError())
            }
            return unsafe Handle(rawValue: handle)
        }

        @unsafe
        public static func close(_ handle: Handle) throws(Loader.Error) {

            ISO.`9945`.Loader.Error.clear()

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
