#if File
    import Either
    public import Standard_Library_Extensions_Span

    extension ISO.`9945`.Kernel.File.Handle {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public borrowing func read(
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Read.read(descriptor, into: buffer)
            } catch {
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .read))
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public borrowing func pread(
            into buffer: UnsafeMutableRawBufferPointer,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Read.pread(descriptor, into: buffer, at: offset)
            } catch {
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .read))
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Handle {

        public borrowing func read(
            into span: inout Span<Byte>.Mutable
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try ISO.`9945`.Kernel.IO.Read.read(descriptor, into: &span)
            } catch {
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .read))
            }
        }

        public borrowing func pread(
            into span: inout Span<Byte>.Mutable,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try ISO.`9945`.Kernel.IO.Read.pread(descriptor, into: &span, at: offset)
            } catch {
                if error.code.isInterrupted {
                    throw .right(.occurred)
                }
                throw .left(ISO.`9945`.Kernel.File.Handle.Error(from: error, operation: .read))
            }
        }
    }
#endif
