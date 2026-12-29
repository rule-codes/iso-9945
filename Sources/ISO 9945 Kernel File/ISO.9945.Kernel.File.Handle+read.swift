#if File
    import Either
    public import Standard_Library_Extensions_Span

    extension ISO.`9945`.Kernel.File.Handle {

        @unsafe
        public borrowing func read(
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Read.read(descriptor, into: buffer)
            } catch {
                throw Either(error)
            }
        }

        @unsafe
        public borrowing func pread(
            into buffer: UnsafeMutableRawBufferPointer,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try unsafe ISO.`9945`.Kernel.IO.Read.pread(descriptor, into: buffer, at: offset)
            } catch {
                throw Either(error)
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
                throw Either(error)
            }
        }

        public borrowing func pread(
            into span: inout Span<Byte>.Mutable,
            at offset: ISO.`9945`.Kernel.File.Offset
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) -> Cardinal {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try ISO.`9945`.Kernel.IO.Read.pread(descriptor, into: &span, at: offset)
            } catch {
                throw Either(error)
            }
        }
    }
#endif
