#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    extension ISO.`9945`.Kernel.Copy.Error {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension ISO.`9945`.Kernel.Copy.Error.Test.Unit {
        @Test
        func `errnos with a meaning for a copy keep their case`() {
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EBADF) == .invalidDescriptor)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EXDEV) == .crossDevice)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: ENOSPC) == .noSpace)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EIO) == .io)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EACCES) == .permissionDenied)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EPERM) == .permissionDenied)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: ENOENT) == .notFound)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EEXIST) == .exists)
        }

        @Test
        func `errnos for an unsupported copy report unsupported`() {
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EINVAL) == .unsupported)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: ENOTSUP) == .unsupported)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: EOPNOTSUPP) == .unsupported)
            #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: ENOSYS) == .unsupported)
        }
    }

    extension ISO.`9945`.Kernel.Copy.Error.Test.`Edge Case` {
        @Test
        func `errnos without a case pass through as platform errors`() {
            for errno in [EISDIR, EFBIG, EOVERFLOW, ETXTBSY, EROFS, ENOMEM] {
                #expect(ISO.`9945`.Kernel.Copy.Error(posixErrno: errno) == .platform(code: .posix(errno)))
            }
        }
    }
#endif
