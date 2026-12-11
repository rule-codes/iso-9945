#if Terminal
    extension Terminal.Stream.Read {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public func callAsFunction(
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
            try unsafe ISO.`9945`.Kernel.IO.Read.read(stream, into: buffer)
        }
    }
#endif
