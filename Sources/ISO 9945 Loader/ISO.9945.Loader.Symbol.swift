#if Loader && (canImport(Darwin) || canImport(Glibc) || canImport(Musl))

    public import ISO_9945
    public import Loader

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Loader.Symbol {

        @unsafe
        public static func lookup(
            name: UnsafePointer<CChar>,
            handle: UnsafeMutableRawPointer?
        ) throws(Loader.Error) -> UnsafeRawPointer {
            ISO.`9945`.Loader.Error.clear()

            let symbol = unsafe dlsym(handle, name)

            if let message = ISO.`9945`.Loader.Error.pendingError() {
                throw .symbol(message)
            }

            guard let symbol = unsafe symbol else {
                throw .symbol(Loader.Message("symbol resolved to NULL (no dlerror)"))
            }

            return UnsafeRawPointer(symbol)
        }
    }
#endif
