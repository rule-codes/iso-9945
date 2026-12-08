#if File
    import Error
    public import ISO_9945
    @_spi(Syscall) import ISO_9945_Kernel_File
    import Path

    public enum KernelIOTest {

        #if Environment
            public static func makeTempPath(prefix: Swift::String = "io-test") -> Swift::String {
                KernelIOTest.Temporary.filePath(prefix: prefix)
            }
        #endif

        public static func open(
            at path: Swift::String
        ) throws(Path.String.Error<ISO.`9945`.Kernel.File.Open.Error>) -> ISO.`9945`.Kernel.Descriptor {
            try Path.scope(path) {
                (p: borrowing Path.Borrowed) throws(ISO.`9945`.Kernel.File.Open.Error) -> ISO.`9945`.Kernel.Descriptor in
                try ISO.`9945`.Kernel.File.Open.open(
                    path: p,
                    mode: .readWrite,
                    permissions: .ownerReadWrite,
                    options: [.create, .truncate, .exclusive]
                )
            }
        }

        public static func write(
            _ content: Swift::String,
            to fd: borrowing ISO.`9945`.Kernel.Descriptor
        ) {
            var bytes = Array(content.utf8)
            do {
                _ = try bytes.withUnsafeMutableBytes { ptr in
                    try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: UnsafeRawBufferPointer(ptr))
                }
            } catch {
            }
        }

        public static func cleanup(path: Swift::String) {
            do {
                try Path.scope(path) { p in
                    try ISO.`9945`.Kernel.File.Delete.delete(p)
                }
            } catch {
            }
        }
    }
#endif
