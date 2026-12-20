#if File
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Close {

        internal static func close(_ fd: Int32) -> Int32 {
            #if canImport(Darwin)
                return Darwin.close(fd)
            #elseif canImport(Glibc)
                return Glibc.close(fd)
            #elseif canImport(Musl)
                return Musl.close(fd)
            #else
                #error("ISO.9945.Kernel.Close: unsupported platform (no Darwin, Glibc, or Musl)")
            #endif
        }
    }
#endif
