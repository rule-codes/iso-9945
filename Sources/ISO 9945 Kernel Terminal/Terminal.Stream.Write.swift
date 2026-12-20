#if Terminal
    extension Terminal.Stream.Write {

        @discardableResult
        public func callAsFunction(
            _ bytes: some Swift::Sequence<Byte>
        ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
            let array = ContiguousArray<Byte>(bytes)
            return try array.withUnsafeBufferPointer {
                (buffer: UnsafeBufferPointer<Byte>) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal in
                let raw = UnsafeRawBufferPointer(buffer)
                return try unsafe write(raw)
            }
        }

        private func write(
            _ raw: UnsafeRawBufferPointer
        ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
            var written = 0
            while written < raw.count {
                let remaining = unsafe UnsafeRawBufferPointer(rebasing: raw[written..<raw.count])
                do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                    let n = try unsafe ISO.`9945`.Kernel.IO.Write.write(stream, from: remaining)
                    written += Int(bitPattern: n)
                } catch let error {
                    if error.code.isInterrupted {
                        continue
                    }
                    throw error
                }
            }
            return Cardinal(UInt(written))
        }
    }
#endif

#if Terminal
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension Terminal.Stream.Write {

        public func unblock() throws(Error::Error) {
            let descriptor = Int32(stream)
            let flags = fcntl(descriptor, F_GETFL)
            guard flags >= 0 else { throw Error::Error.current(operation: "fcntl F_GETFL") }
            guard fcntl(descriptor, F_SETFL, flags | O_NONBLOCK) >= 0 else {
                throw Error::Error.current(operation: "fcntl F_SETFL")
            }
        }
    }
#endif
