internal import ISO_9945_C_Library

#if !os(Windows)

    extension ISO.`9945`.Kernel.Copy.Error {

        public init(posixErrno: Int32) {
            switch posixErrno {
            case EBADF:
                self = .invalidDescriptor

            case EXDEV:
                self = .crossDevice

            case ENOSPC:
                self = .noSpace

            case EIO:
                self = .io

            case EACCES, EPERM:
                self = .permissionDenied

            case ENOENT:
                self = .notFound

            case EEXIST:
                self = .exists

            case EINVAL, ENOTSUP, EOPNOTSUPP, ENOSYS:
                self = .unsupported

            default:
                self = .platform(code: .posix(posixErrno))
            }
        }
    }

#endif
