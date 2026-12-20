#if Terminal
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.IO.Write {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public static func write(
            _ stream: Terminal.Stream,
            from buffer: UnsafeRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            return try ISO.`9945`.Kernel.Syscall.count(
                unsafe ISO_9945_C_Library::write(Int32(stream), baseAddress, buffer.count),
                orThrow: Error.current()
            )
        }
    }

    extension ISO.`9945`.Kernel.IO.Write.Error {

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
