#if File
    import Either

    extension ISO.`9945`.Kernel.File.Handle {

        @unsafe
        public borrowing func write(
            from buffer: UnsafeRawBufferPointer
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Write.write(descriptor, from: buffer)
            } catch {
                throw Either(error)
            }
        }

        @unsafe
        public borrowing func pwrite(
            from buffer: UnsafeRawBufferPointer,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Write.pwrite(descriptor, from: buffer, at: offset)
            } catch {
                throw Either(error)
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Handle {

        public borrowing func write(
            from span: Swift::Span<Byte>
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return try ISO.`9945`.Kernel.IO.Write.write(descriptor, from: span)
            } catch {
                throw Either(error)
            }
        }

        public borrowing func pwrite(
            from span: Swift::Span<Byte>,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return try ISO.`9945`.Kernel.IO.Write.pwrite(descriptor, from: span, at: offset)
            } catch {
                throw Either(error)
            }
        }
    }
#endif
