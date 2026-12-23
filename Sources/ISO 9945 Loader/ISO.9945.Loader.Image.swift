#if Loader && (canImport(Darwin) || canImport(Glibc) || canImport(Musl))

    public import ISO_9945
    public import Loader
    public import String
    internal import ISO_9945_C_Library
    internal import ISO_9945_Shims

    extension ISO.`9945`.Loader.Image {

        @unsafe
        public static func path(containing address: UnsafeRawPointer) -> String::String? {
            guard let name = unsafe iso9945_dladdr_fname(address) else {
                return nil
            }
            let bytes = unsafe UnsafePointer<UInt8>(name)
            let view = unsafe String::String.Borrowed(bytes, count: String::String.count(of: bytes))
            return String::String(copying: view)
        }
    }
#endif
