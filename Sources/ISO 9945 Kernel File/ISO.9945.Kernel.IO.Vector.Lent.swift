#if File
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.IO.Vector {

        @unsafe
        public static func read(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into segments: UnsafeBufferPointer<Segment>
        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
            guard descriptor.isValid else { throw .handle(.invalid) }
            let fd = descriptor._rawValue
            let result = unsafe segments.withMemoryRebound(to: iovec.self) { vectors in
                unsafe readv(fd, vectors.baseAddress, Int32(clamping: vectors.count))
            }
            return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.IO.Read.Error.current())
        }

        @unsafe
        public static func write(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            from segments: UnsafeBufferPointer<Segment>
        ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
            guard descriptor.isValid else { throw .handle(.invalid) }
            let fd = descriptor._rawValue
            let result = unsafe segments.withMemoryRebound(to: iovec.self) { vectors in
                unsafe writev(fd, vectors.baseAddress, Int32(clamping: vectors.count))
            }
            return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.IO.Write.Error.current())
        }
    }
#endif
