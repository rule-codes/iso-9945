#if Directory
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Directory {

        @safe
        public final class Stream {
            #if canImport(Darwin)
                private var dir: UnsafeMutablePointer<DIR>?

                init(dir: UnsafeMutablePointer<DIR>) {
                    unsafe self.dir = dir
                }
            #else
                private var dir: OpaquePointer?

                init(dir: OpaquePointer) {
                    unsafe self.dir = dir
                }
            #endif

            deinit {
                if let d = unsafe dir {
                    unsafe closedir(d)
                }
            }
        }
    }

    extension ISO.`9945`.Kernel.Directory.Stream {

        public func close() {
            if let d = unsafe dir {
                unsafe closedir(d)
                unsafe self.dir = nil
            }
        }

        public func next() throws(ISO.`9945`.Kernel.Directory.Error) -> ISO.`9945`.Kernel.Directory.Entry? {
            guard let d = unsafe dir else {
                throw ISO.`9945`.Kernel.Directory.Error.closed
            }

            errno = 0
            guard let entry = unsafe readdir(d) else {

                if errno != 0 {
                    throw ISO.`9945`.Kernel.Directory.Error.currentRead()
                }
                return nil
            }

            return unsafe ISO.`9945`.Kernel.Directory.Entry(record: entry)
        }
    }
#endif
