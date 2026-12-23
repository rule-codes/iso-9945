internal import ISO_9945_C_Library

#if !os(Windows)

    extension Error::Error.Code {

        public static func captureErrno() -> Self {
            .posix(errno)
        }
    }

    extension Error::Error.Code {
        public static let success = Self.posix(0)
        public static let ENOENT = Self.posix(ISO_9945_C_Library::ENOENT)
        public static let EACCES = Self.posix(ISO_9945_C_Library::EACCES)
        public static let EPERM = Self.posix(ISO_9945_C_Library::EPERM)
        public static let EEXIST = Self.posix(ISO_9945_C_Library::EEXIST)
        public static let EISDIR = Self.posix(ISO_9945_C_Library::EISDIR)
        public static let ENOTDIR = Self.posix(ISO_9945_C_Library::ENOTDIR)
        public static let ENOTEMPTY = Self.posix(ISO_9945_C_Library::ENOTEMPTY)
        public static let EBADF = Self.posix(ISO_9945_C_Library::EBADF)
        public static let EINVAL = Self.posix(ISO_9945_C_Library::EINVAL)
        public static let EINTR = Self.posix(ISO_9945_C_Library::EINTR)
        public static let EMFILE = Self.posix(ISO_9945_C_Library::EMFILE)
        public static let ENFILE = Self.posix(ISO_9945_C_Library::ENFILE)
        public static let EIO = Self.posix(ISO_9945_C_Library::EIO)
        public static let ENOSPC = Self.posix(ISO_9945_C_Library::ENOSPC)
        public static let EROFS = Self.posix(ISO_9945_C_Library::EROFS)
        public static let EAGAIN = Self.posix(ISO_9945_C_Library::EAGAIN)
        public static let EWOULDBLOCK = Self.posix(ISO_9945_C_Library::EWOULDBLOCK)
        public static let EXDEV = Self.posix(ISO_9945_C_Library::EXDEV)
        public static let ELOOP = Self.posix(ISO_9945_C_Library::ELOOP)
        public static let ENAMETOOLONG = Self.posix(ISO_9945_C_Library::ENAMETOOLONG)
        public static let ENOMEM = Self.posix(ISO_9945_C_Library::ENOMEM)
        public static let EPIPE = Self.posix(ISO_9945_C_Library::EPIPE)
        public static let ECONNRESET = Self.posix(ISO_9945_C_Library::ECONNRESET)
        public static let ECONNABORTED = Self.posix(ISO_9945_C_Library::ECONNABORTED)
        public static let ENOTCONN = Self.posix(ISO_9945_C_Library::ENOTCONN)
        public static let ECONNREFUSED = Self.posix(ISO_9945_C_Library::ECONNREFUSED)
        public static let EADDRINUSE = Self.posix(ISO_9945_C_Library::EADDRINUSE)
        public static let ESPIPE = Self.posix(ISO_9945_C_Library::ESPIPE)
        public static let EBUSY = Self.posix(ISO_9945_C_Library::EBUSY)
        public static let EMLINK = Self.posix(ISO_9945_C_Library::EMLINK)
        public static let EDQUOT = Self.posix(ISO_9945_C_Library::EDQUOT)
        public static let EOVERFLOW = Self.posix(ISO_9945_C_Library::EOVERFLOW)
        public static let EFAULT = Self.posix(ISO_9945_C_Library::EFAULT)
        public static let ENOLCK = Self.posix(ISO_9945_C_Library::ENOLCK)
        public static let EDEADLK = Self.posix(ISO_9945_C_Library::EDEADLK)
        public static let ENOTSUP = Self.posix(ISO_9945_C_Library::ENOTSUP)
        public static let ENOBUFS = Self.posix(ISO_9945_C_Library::ENOBUFS)
        public static let EOPNOTSUPP = Self.posix(ISO_9945_C_Library::EOPNOTSUPP)
        public static let ENOSYS = Self.posix(ISO_9945_C_Library::ENOSYS)
        public static let ENXIO = Self.posix(ISO_9945_C_Library::ENXIO)
        public static let ENODEV = Self.posix(ISO_9945_C_Library::ENODEV)
        public static let EINPROGRESS = Self.posix(ISO_9945_C_Library::EINPROGRESS)
    }

    extension Error::Error.Code {

        @inlinable
        public var isInProgress: Bool {
            self == .EINPROGRESS
        }
    }

    extension Error::Error.Code {

        @inlinable
        public var isInterrupted: Bool {
            self == .EINTR
        }
    }

    extension Error::Error.Code {

        public var posixMessage: Swift::String? {
            switch self {
            case .posix(let rawValue):
                return Swift::withUnsafeTemporaryAllocation(of: CChar.self, capacity: 256) { buffer -> Swift::String? in
                    guard let base = buffer.baseAddress else {
                        preconditionFailure("A non-empty buffer has a base address")
                    }
                    unsafe base.initialize(repeating: 0, count: buffer.count)
                    let result = unsafe strerror_r(rawValue, base, buffer.count)
                    guard result == 0 else { return nil }
                    return unsafe Swift::String(cString: base)
                }

            case .win32:
                return nil
            }
        }
    }

#endif
