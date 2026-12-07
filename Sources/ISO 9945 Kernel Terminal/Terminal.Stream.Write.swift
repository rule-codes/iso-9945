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
