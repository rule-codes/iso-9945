#if File
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.IO {

        public enum Vector {}
    }

    extension ISO.`9945`.Kernel.IO.Vector {

        fileprivate static var iovMax: Int {
            max(sysconf(Int32(truncatingIfNeeded: _SC_IOV_MAX)), 16)
        }
    }

    extension ISO.`9945`.Kernel.IO.Vector {

        @_spi(Syscall)
        public static func read(
            fd: Int32,
            buffers: [Segment]
        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {

            guard unsafe !buffers.isEmpty, unsafe buffers.count <= Self.iovMax,
                let count = unsafe Int32(exactly: buffers.count)
            else {
                throw .platform(Error::Error(code: .posix(EINVAL)))
            }
            let iovecs = unsafe buffers.map { unsafe $0.cValue }
            let result = iovecs.withUnsafeBufferPointer { vectors in
                unsafe readv(fd, vectors.baseAddress, count)
            }

            return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.IO.Read.Error.current())
        }
    }

    extension ISO.`9945`.Kernel.IO.Vector {

        @_spi(Syscall)
        public static func write(
            fd: Int32,
            buffers: [Segment]
        ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {

            guard unsafe !buffers.isEmpty, unsafe buffers.count <= Self.iovMax,
                let count = unsafe Int32(exactly: buffers.count)
            else {
                throw .platform(Error::Error(code: .posix(EINVAL)))
            }
            let iovecs = unsafe buffers.map { unsafe $0.cValue }
            let result = iovecs.withUnsafeBufferPointer { vectors in
                unsafe writev(fd, vectors.baseAddress, count)
            }

            return try ISO.`9945`.Kernel.Syscall.count(result, orThrow: ISO.`9945`.Kernel.IO.Write.Error.current())
        }
    }

    extension ISO.`9945`.Kernel.IO.Vector {

        public static func read(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            buffers: [Segment]
        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return try unsafe read(fd: descriptor._rawValue, buffers: buffers)
        }

        public static func write(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            buffers: [Segment]
        ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return try unsafe write(fd: descriptor._rawValue, buffers: buffers)
        }
    }
#endif
