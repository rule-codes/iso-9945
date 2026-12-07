#if Terminal
    extension Terminal.Stream.Read {

        public func callAsFunction(
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
            try unsafe ISO.`9945`.Kernel.IO.Read.read(stream, into: buffer)
        }
    }
#endif
