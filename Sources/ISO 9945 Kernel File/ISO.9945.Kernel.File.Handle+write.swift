#if File
    import Either

    extension ISO.`9945`.Kernel.File.Handle {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public borrowing func write(
            from buffer: UnsafeRawBufferPointer
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Write.write(descriptor, from: buffer)
            } catch {
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .write))
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public borrowing func pwrite(
            from buffer: UnsafeRawBufferPointer,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Write.pwrite(descriptor, from: buffer, at: offset)
            } catch {
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .write))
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
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .write))
            }
        }

        public borrowing func pwrite(
            from span: Swift::Span<Byte>,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return try ISO.`9945`.Kernel.IO.Write.pwrite(descriptor, from: span, at: offset)
            } catch {
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .write))
            }
        }
    }
#endif
