#if File
    import Either
    import Error
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    import Path
    import Testing
    import Time

    @testable @_spi(Syscall) import ISO_9945_Kernel_File

    private typealias Kernel = ISO.`9945`.Kernel
    private typealias File = ISO.`9945`.Kernel.File

    private func error<E>(of code: Int32, _ current: () -> E) -> E {
        errno = code
        return current()
    }

    private func platform(_ code: Error::Error.Code) -> Error::Error { Error::Error(code: code) }

    @Suite
    struct `ISO 9945.Kernel.File.Errno Tests` {
        @Test
        func `changing permissions names why the system refused`() {
            typealias Refusal = File.Attributes.Error
            let expected: [(Int32, Refusal)] = [
                (ENOENT, .path(.notFound)), (ENAMETOOLONG, .path(.tooLong)), (ELOOP, .path(.loop)),
                (EACCES, .permission(.forbidden)), (EPERM, .permission(.notPermitted)),
                (EROFS, .permission(.readOnlyFilesystem)), (EIO, .io(.hardware)),
                (EBADF, .platform(platform(.EBADF))),
            ]
            for (code, refusal) in expected { #expect(error(of: code, Refusal.current) == refusal) }
        }

        @Test
        func `changing the owner names why the system refused`() {
            typealias Refusal = File.Chown.Error
            let expected: [(Int32, Refusal)] = [
                (ENOENT, .path(.notFound)), (ENAMETOOLONG, .path(.tooLong)), (ELOOP, .path(.loop)),
                (EACCES, .permission(.forbidden)), (EPERM, .permission(.notPermitted)),
                (EROFS, .permission(.readOnlyFilesystem)), (EIO, .io(.hardware)),
                (EBADF, .platform(platform(.EBADF))),
            ]
            for (code, refusal) in expected { #expect(error(of: code, Refusal.current) == refusal) }
        }

        @Test
        func `setting times names why the system refused`() {
            typealias Refusal = File.Times.Error
            let expected: [(Int32, Refusal)] = [
                (ENOENT, .path(.notFound)), (ENAMETOOLONG, .path(.tooLong)), (ELOOP, .path(.loop)),
                (EACCES, .permission(.forbidden)), (EPERM, .permission(.notPermitted)),
                (EROFS, .permission(.readOnlyFilesystem)), (EIO, .io(.hardware)),
                (EBADF, .platform(platform(.EBADF))),
            ]
            for (code, refusal) in expected { #expect(error(of: code, Refusal.current) == refusal) }
        }

        @Test
        func `deleting names why the system refused`() {
            typealias Refusal = File.Delete.Error
            let expected: [(Int32, Refusal)] = [
                (ENOENT, .notFound), (EACCES, .permission), (EPERM, .notPermitted), (EISDIR, .isDirectory),
                (ENOTDIR, .notDirectory), (EROFS, .readOnly), (EBUSY, .busy), (ELOOP, .loop),
                (ENAMETOOLONG, .nameTooLong), (EIO, .platform(platform(.EIO))),
            ]
            for (code, refusal) in expected { #expect(error(of: code, Refusal.current) == refusal) }
        }

        @Test
        func `moving names why the system refused`() {
            typealias Refusal = File.Move.Error
            let expected: [(Int32, Refusal)] = [
                (ENOENT, .notFound), (EACCES, .permission), (EPERM, .notPermitted), (EXDEV, .crossDevice),
                (EEXIST, .exists), (ENOTSUP, .notSupported), (ENOTEMPTY, .notEmpty), (ENOTDIR, .notDirectory),
                (EINVAL, .invalidArgument), (EISDIR, .isDirectory), (EROFS, .readOnly), (ELOOP, .loop),
                (ENAMETOOLONG, .nameTooLong), (ENOSPC, .noSpace), (EIO, .platform(platform(.EIO))),
            ]
            for (code, refusal) in expected { #expect(error(of: code, Refusal.current) == refusal) }
        }

        @Test
        func `linking names why the system refused`() {
            typealias Refusal = Kernel.Link.Error
            let expected: [(Int32, Refusal)] = [
                (ENOENT, .notFound), (EACCES, .permission), (EPERM, .notPermitted), (EEXIST, .exists),
                (EXDEV, .crossDevice), (EISDIR, .isDirectory), (ENOTDIR, .notDirectory), (EROFS, .readOnly),
                (EMLINK, .tooManyLinks), (ENOSPC, .noSpace), (ELOOP, .loop), (ENAMETOOLONG, .nameTooLong),
                (EIO, .platform(platform(.EIO))),
            ]
            for (code, refusal) in expected { #expect(error(of: code, Refusal.current) == refusal) }
        }

        @Test
        func `making and reading a symbolic link name why the system refused`() {
            typealias Refusal = Kernel.Link.Symbolic.Error
            let created: [(Int32, Refusal)] = [
                (ENOENT, .notFound), (EACCES, .permission), (EPERM, .notPermitted), (EEXIST, .exists),
                (ENOTDIR, .notDirectory), (EROFS, .readOnly), (ENOSPC, .noSpace), (ELOOP, .loop),
                (ENAMETOOLONG, .nameTooLong), (EIO, .platform(platform(.EIO))),
            ]
            for (code, refusal) in created { #expect(error(of: code, Refusal.currentCreate) == refusal) }
            let read: [(Int32, Refusal)] = [
                (ENOENT, .notFound), (EACCES, .permission), (EINVAL, .notSymbolicLink), (ENOTDIR, .notDirectory),
                (ELOOP, .loop), (ENAMETOOLONG, .nameTooLong), (EIO, .platform(platform(.EIO))),
            ]
            for (code, refusal) in read { #expect(error(of: code, Refusal.currentRead) == refusal) }
        }

        @Test
        func `a refusal gives back the number the system gave`() {
            for code in [ENOENT, EACCES, EPERM, EROFS, ELOOP, ENAMETOOLONG, EIO] {
                #expect(error(of: code, File.Delete.Error.current).code == .posix(code))
                #expect(error(of: code, File.Move.Error.current).code == .posix(code))
                #expect(error(of: code, Kernel.Link.Error.current).code == .posix(code))
                #expect(error(of: code, Kernel.Link.Symbolic.Error.currentCreate).code == .posix(code))
                #expect(error(of: code, File.Attributes.Error.current).code == .posix(code))
                #expect(error(of: code, File.Times.Error.current).code == .posix(code))
                #expect(error(of: code, File.Chown.Error.current).code == .posix(code))
            }
        }

        @Test
        func `seeking names why the system refused`() {
            typealias Refusal = File.Seek.Error
            let expected: [(Int32, Refusal)] = [
                (EBADF, .invalidDescriptor), (EINVAL, .invalidSeek), (ESPIPE, .notSeekable), (EOVERFLOW, .overflow),
                (EIO, .platform(code: .EIO)),
            ]
            for (code, refusal) in expected { #expect(error(of: code, Refusal.current) == refusal) }
        }

        @Test
        func `duplicating names why the system refused, in words too`() {
            typealias Refusal = Kernel.Descriptor.Duplicate.Error
            let expected: [(Int32, Refusal, Swift::String)] = [
                (EBADF, .handle(.invalid), "handle: \(Kernel.Descriptor.Validity.Error.invalid)"),
                (EMFILE, .tooManyOpen, "Too many file descriptors open"),
                (EIO, .platform(platform(.EIO)), "\(platform(.EIO))"),
            ]
            for (code, refusal, text) in expected {
                #expect(error(of: code, Refusal.current) == refusal)
                #expect(refusal.description == text)
            }
        }

        @Test
        func `other refusals keep a bad descriptor apart from the rest`() {
            #expect(error(of: EBADF, File.Control.Error.current) == .handle(.invalid))
            #expect(error(of: EIO, File.Control.Error.current) == .platform(platform(.EIO)))
            #expect(error(of: EBADF, File.Flush.Error.current) == .handle(.invalid))
            #expect(error(of: EIO, File.Flush.Error.current) == .platform(platform(.EIO)))
            #expect(File.Stats.Error(posixErrno: EBADF) == .handle(.invalid))
            #expect(File.Stats.Error(posixErrno: EIO) == .platform(platform(.EIO)))
            #expect(error(of: EACCES, File.Open.Error.current) == File.Open.Error(code: .EACCES))
            #expect(error(of: ENOENT, Path.Canonical.Error.current) == .path(.notFound))
            #expect(error(of: EIO, Path.Canonical.Error.current) == .platform(platform(.EIO)))
        }

        @Test
        func `reading and writing tell a wait apart from a failure`() {
            #expect(error(of: EAGAIN, Kernel.IO.Read.Error.current) == .blocking(.wouldBlock))
            #expect(error(of: EAGAIN, Kernel.IO.Write.Error.current) == .blocking(.wouldBlock))
            #expect(error(of: EIO, Kernel.IO.Read.Error.current) == .platform(platform(.EIO)))
            #expect(error(of: EIO, Kernel.IO.Write.Error.current) == .platform(platform(.EIO)))
            #expect(
                File.Handle.Error(from: Kernel.IO.Read.Error.blocking(.wouldBlock), operation: .read)
                    == .platform(code: .EAGAIN, operation: .read)
            )
            #expect(
                File.Handle.Error(from: Kernel.IO.Write.Error.blocking(.wouldBlock), operation: .write)
                    == .platform(code: .EAGAIN, operation: .write)
            )
        }

        @Test
        func `a handle tells an interruption apart from a failure`() {
            typealias Refusal = Either<File.Handle.Error, Kernel.Interrupt>
            #expect(Refusal(Kernel.IO.Read.Error.platform(platform(.EINTR))) == .right(.occurred))
            #expect(Refusal(Kernel.IO.Write.Error.platform(platform(.EINTR))) == .right(.occurred))
            #expect(Refusal(Kernel.IO.Read.Error.platform(platform(.EIO))) == .left(.platform(code: .EIO, operation: .read)))
            #expect(
                Refusal(Kernel.IO.Write.Error.platform(platform(.EIO))) == .left(.platform(code: .EIO, operation: .write))
            )
        }

        @Test
        func `each file type of a mode has its kind`() {
            let expected: [(mode_t, File.Stats.Kind)] = [
                (S_IFREG, .regular), (S_IFDIR, .directory), (S_IFLNK, .link(.symbolic)), (S_IFBLK, .device(.block)),
                (S_IFCHR, .device(.character)), (S_IFIFO, .fifo), (S_IFSOCK, .socket), (0, .unknown),
            ]
            for (mode, kind) in expected { #expect(File.Stats.Kind(mode: mode | 0o644) == kind) }
        }

        @Test
        func `a status time holds nanoseconds below a second, and is refused otherwise`() throws {
            let last = try Time::Time.Instant(status: timespec(tv_sec: -5, tv_nsec: 999_999_999))
            #expect(last.seconds == -5)
            #expect(last.nanoseconds == 999_999_999)
            for nanoseconds in [-1, 1_000_000_000, Int.max, Int.min] {
                #expect(throws: File.Stats.Error.platform(platform(.EOVERFLOW))) {
                    try Time::Time.Instant(status: timespec(tv_sec: 0, tv_nsec: nanoseconds))
                }
            }
        }

        @Test
        func `the space available is the number of blocks times their size, or an error above 64 bits`() throws {
            func stats(blocks: UInt, of size: UInt64) -> File.System.Stats {
                File.System.Stats(
                    options: [],
                    type: nil,
                    blockSize: File.System.Block.Size(size),
                    blocks: 0,
                    freeBlocks: 0,
                    availableBlocks: File.System.Block.Count(_unchecked: Cardinal(blocks)),
                    files: 0,
                    freeFiles: 0,
                    fsid: File.System.ID(_unchecked: 0),
                    nameMax: 255
                )
            }
            #expect(try stats(blocks: 3, of: 4096).available == 12288)
            #expect(try stats(blocks: .max, of: 1).available == .max)
            for (blocks, size) in [(UInt.max, UInt64(2)), (1 << 63, 2), (1 << 52, 4096)] {
                #expect(throws: File.System.Stats.Error.platform(platform(.EOVERFLOW))) {
                    try stats(blocks: blocks, of: size).available
                }
            }
        }
    }
#endif
