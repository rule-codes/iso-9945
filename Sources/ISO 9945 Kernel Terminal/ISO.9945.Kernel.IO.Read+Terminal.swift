#if Terminal
    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.IO.Read {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public static func read(
            _ stream: Terminal.Stream,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            #if canImport(Darwin)
                return try ISO.`9945`.Kernel.Syscall.count(
                    unsafe Darwin.read(stream.rawValue, baseAddress, buffer.count),
                    orThrow: Error.current()
                )
            #elseif canImport(Musl)
                return try ISO.`9945`.Kernel.Syscall.count(
                    unsafe Musl.read(stream.rawValue, baseAddress, buffer.count),
                    orThrow: Error.current()
                )
            #elseif canImport(Glibc)
                return try ISO.`9945`.Kernel.Syscall.count(
                    unsafe Glibc.read(stream.rawValue, baseAddress, buffer.count),
                    orThrow: Error.current()
                )
            #endif
        }
    }

    extension ISO.`9945`.Kernel.IO.Read.Error {

        fileprivate static func current() -> Self {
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
