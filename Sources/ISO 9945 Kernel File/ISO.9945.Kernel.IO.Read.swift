#if File
    @_spi(Syscall) import ISO_9945
    public import Standard_Library_Extensions_Span

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.IO.Read {

        internal static func read(
            fd: Int32,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
                return try ISO.`9945`.Kernel.Syscall.count(
                    unsafe Darwin.read(fd, baseAddress, buffer.count),
                    orThrow: Error.current()
                )
            #elseif os(Linux)
                #if canImport(Musl)
                    return try ISO.`9945`.Kernel.Syscall.count(
                        unsafe Musl.read(fd, baseAddress, buffer.count),
                        orThrow: Error.current()
                    )
                #else
                    return try ISO.`9945`.Kernel.Syscall.count(
                        unsafe Glibc.read(fd, baseAddress, buffer.count),
                        orThrow: Error.current()
                    )
                #endif
            #else
                #error("ISO.9945.Kernel.IO.Read.read: unsupported platform")
            #endif
        }

        internal static func pread(
            fd: Int32,
            into buffer: UnsafeMutableRawBufferPointer,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
                return try ISO.`9945`.Kernel.Syscall.count(
                    unsafe Darwin.pread(fd, baseAddress, buffer.count, off_t(offset.underlying)),
                    orThrow: Error.current()
                )
            #elseif os(Linux)
                #if canImport(Musl)
                    return try ISO.`9945`.Kernel.Syscall.count(
                        unsafe Musl.pread(fd, baseAddress, buffer.count, off_t(offset.underlying)),
                        orThrow: Error.current()
                    )
                #else
                    return try ISO.`9945`.Kernel.Syscall.count(
                        unsafe Glibc.pread(fd, baseAddress, buffer.count, off_t(offset.underlying)),
                        orThrow: Error.current()
                    )
                #endif
            #else
                #error("ISO.9945.Kernel.IO.Read.pread: unsupported platform")
            #endif
        }
    }

    extension ISO.`9945`.Kernel.IO.Read {

        @_disfavoredOverload
        @unsafe
        public static func read(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return try unsafe read(fd: descriptor._rawValue, into: buffer)
        }

        @_disfavoredOverload
        @unsafe
        public static func pread(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            return try unsafe pread(fd: descriptor._rawValue, into: buffer, at: offset)
        }
    }

    extension ISO.`9945`.Kernel.IO.Read {

        public static func read(
            _ lent: ISO.`9945`.Kernel.Descriptor.Lent,
            into span: inout Span<Byte>.Mutable
        ) throws(Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal in
                try unsafe read(fd: lent.number, into: buffer)
            }
        }
    }

    extension ISO.`9945`.Kernel.IO.Read {

        @_disfavoredOverload
        public static func read(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into output: inout Span<Byte>.Output
        ) throws(Error) -> Cardinal {
            try unsafe output.withUnsafeMutableBufferPointer {
                (
                    buffer: UnsafeMutableBufferPointer<Byte>,
                    initializedCount: inout Int
                ) throws(Error) -> Cardinal in
                let rawBuffer = UnsafeMutableRawBufferPointer(buffer)
                let count = try unsafe read(
                    descriptor,
                    into: UnsafeMutableRawBufferPointer(rebasing: rawBuffer[initializedCount...])
                )
                initializedCount += Int(bitPattern: count)
                return count
            }
        }

        @_disfavoredOverload
        public static func read(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into span: inout Span<Byte>.Mutable
        ) throws(Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal in
                try unsafe read(descriptor, into: buffer)
            }
        }

        @_disfavoredOverload
        public static func pread(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            into span: inout Span<Byte>.Mutable,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Error) -> Cardinal in
                try unsafe pread(descriptor, into: buffer, at: offset)
            }
        }
    }

    extension ISO.`9945`.Kernel.IO.Read.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            if let handleError = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                return .handle(handleError)
            }
            if let blockingError = ISO.`9945`.Kernel.IO.Blocking.Error(code: code) {
                return .blocking(blockingError)
            }
            return .platform(Error::Error(code: code))
        }
    }
#endif
