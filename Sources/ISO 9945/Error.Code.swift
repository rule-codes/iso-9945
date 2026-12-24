internal import ISO_9945_C_Library

#if !os(Windows)

    extension Error::Error.Code {

        public static func captureErrno() -> Self {
            .posix(errno)
        }
    }

    extension Error::Error.Code {
        public static let success = Self.posix(0)
        public static let E2BIG = Self.posix(ISO_9945_C_Library::E2BIG)
        public static let EACCES = Self.posix(ISO_9945_C_Library::EACCES)
        public static let EADDRINUSE = Self.posix(ISO_9945_C_Library::EADDRINUSE)
        public static let EADDRNOTAVAIL = Self.posix(ISO_9945_C_Library::EADDRNOTAVAIL)
        public static let EAFNOSUPPORT = Self.posix(ISO_9945_C_Library::EAFNOSUPPORT)
        public static let EAGAIN = Self.posix(ISO_9945_C_Library::EAGAIN)
        public static let EALREADY = Self.posix(ISO_9945_C_Library::EALREADY)
        public static let EBADF = Self.posix(ISO_9945_C_Library::EBADF)
        public static let EBADMSG = Self.posix(ISO_9945_C_Library::EBADMSG)
        public static let EBUSY = Self.posix(ISO_9945_C_Library::EBUSY)
        public static let ECANCELED = Self.posix(ISO_9945_C_Library::ECANCELED)
        public static let ECHILD = Self.posix(ISO_9945_C_Library::ECHILD)
        public static let ECONNABORTED = Self.posix(ISO_9945_C_Library::ECONNABORTED)
        public static let ECONNREFUSED = Self.posix(ISO_9945_C_Library::ECONNREFUSED)
        public static let ECONNRESET = Self.posix(ISO_9945_C_Library::ECONNRESET)
        public static let EDEADLK = Self.posix(ISO_9945_C_Library::EDEADLK)
        public static let EDESTADDRREQ = Self.posix(ISO_9945_C_Library::EDESTADDRREQ)
        public static let EDOM = Self.posix(ISO_9945_C_Library::EDOM)
        public static let EDQUOT = Self.posix(ISO_9945_C_Library::EDQUOT)
        public static let EEXIST = Self.posix(ISO_9945_C_Library::EEXIST)
        public static let EFAULT = Self.posix(ISO_9945_C_Library::EFAULT)
        public static let EFBIG = Self.posix(ISO_9945_C_Library::EFBIG)
        public static let EHOSTUNREACH = Self.posix(ISO_9945_C_Library::EHOSTUNREACH)
        public static let EIDRM = Self.posix(ISO_9945_C_Library::EIDRM)
        public static let EILSEQ = Self.posix(ISO_9945_C_Library::EILSEQ)
        public static let EINPROGRESS = Self.posix(ISO_9945_C_Library::EINPROGRESS)
        public static let EINTR = Self.posix(ISO_9945_C_Library::EINTR)
        public static let EINVAL = Self.posix(ISO_9945_C_Library::EINVAL)
        public static let EIO = Self.posix(ISO_9945_C_Library::EIO)
        public static let EISCONN = Self.posix(ISO_9945_C_Library::EISCONN)
        public static let EISDIR = Self.posix(ISO_9945_C_Library::EISDIR)
        public static let ELOOP = Self.posix(ISO_9945_C_Library::ELOOP)
        public static let EMFILE = Self.posix(ISO_9945_C_Library::EMFILE)
        public static let EMLINK = Self.posix(ISO_9945_C_Library::EMLINK)
        public static let EMSGSIZE = Self.posix(ISO_9945_C_Library::EMSGSIZE)
        public static let EMULTIHOP = Self.posix(ISO_9945_C_Library::EMULTIHOP)
        public static let ENAMETOOLONG = Self.posix(ISO_9945_C_Library::ENAMETOOLONG)
        public static let ENETDOWN = Self.posix(ISO_9945_C_Library::ENETDOWN)
        public static let ENETRESET = Self.posix(ISO_9945_C_Library::ENETRESET)
        public static let ENETUNREACH = Self.posix(ISO_9945_C_Library::ENETUNREACH)
        public static let ENFILE = Self.posix(ISO_9945_C_Library::ENFILE)
        public static let ENOBUFS = Self.posix(ISO_9945_C_Library::ENOBUFS)
        public static let ENODEV = Self.posix(ISO_9945_C_Library::ENODEV)
        public static let ENOENT = Self.posix(ISO_9945_C_Library::ENOENT)
        public static let ENOEXEC = Self.posix(ISO_9945_C_Library::ENOEXEC)
        public static let ENOLCK = Self.posix(ISO_9945_C_Library::ENOLCK)
        public static let ENOLINK = Self.posix(ISO_9945_C_Library::ENOLINK)
        public static let ENOMEM = Self.posix(ISO_9945_C_Library::ENOMEM)
        public static let ENOMSG = Self.posix(ISO_9945_C_Library::ENOMSG)
        public static let ENOPROTOOPT = Self.posix(ISO_9945_C_Library::ENOPROTOOPT)
        public static let ENOSPC = Self.posix(ISO_9945_C_Library::ENOSPC)
        public static let ENOSYS = Self.posix(ISO_9945_C_Library::ENOSYS)
        public static let ENOTCONN = Self.posix(ISO_9945_C_Library::ENOTCONN)
        public static let ENOTDIR = Self.posix(ISO_9945_C_Library::ENOTDIR)
        public static let ENOTEMPTY = Self.posix(ISO_9945_C_Library::ENOTEMPTY)
        public static let ENOTRECOVERABLE = Self.posix(ISO_9945_C_Library::ENOTRECOVERABLE)
        public static let ENOTSOCK = Self.posix(ISO_9945_C_Library::ENOTSOCK)
        public static let ENOTSUP = Self.posix(ISO_9945_C_Library::ENOTSUP)
        public static let ENOTTY = Self.posix(ISO_9945_C_Library::ENOTTY)
        public static let ENXIO = Self.posix(ISO_9945_C_Library::ENXIO)
        public static let EOPNOTSUPP = Self.posix(ISO_9945_C_Library::EOPNOTSUPP)
        public static let EOVERFLOW = Self.posix(ISO_9945_C_Library::EOVERFLOW)
        public static let EOWNERDEAD = Self.posix(ISO_9945_C_Library::EOWNERDEAD)
        public static let EPERM = Self.posix(ISO_9945_C_Library::EPERM)
        public static let EPIPE = Self.posix(ISO_9945_C_Library::EPIPE)
        public static let EPROTO = Self.posix(ISO_9945_C_Library::EPROTO)
        public static let EPROTONOSUPPORT = Self.posix(ISO_9945_C_Library::EPROTONOSUPPORT)
        public static let EPROTOTYPE = Self.posix(ISO_9945_C_Library::EPROTOTYPE)
        public static let ERANGE = Self.posix(ISO_9945_C_Library::ERANGE)
        public static let EROFS = Self.posix(ISO_9945_C_Library::EROFS)
        #if !os(WASI)
            public static let ESOCKTNOSUPPORT = Self.posix(ISO_9945_C_Library::ESOCKTNOSUPPORT)
        #endif
        public static let ESPIPE = Self.posix(ISO_9945_C_Library::ESPIPE)
        public static let ESRCH = Self.posix(ISO_9945_C_Library::ESRCH)
        public static let ESTALE = Self.posix(ISO_9945_C_Library::ESTALE)
        public static let ETIMEDOUT = Self.posix(ISO_9945_C_Library::ETIMEDOUT)
        public static let ETXTBSY = Self.posix(ISO_9945_C_Library::ETXTBSY)
        public static let EWOULDBLOCK = Self.posix(ISO_9945_C_Library::EWOULDBLOCK)
        public static let EXDEV = Self.posix(ISO_9945_C_Library::EXDEV)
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
