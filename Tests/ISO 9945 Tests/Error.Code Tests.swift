import ISO_9945
import ISO_9945_C_Library
import Testing

@Suite
struct `Error.Code Tests` {}

extension `Error.Code Tests` {
    static let standard: [(code: Error::Error.Code, number: Int32)] = [
        (.E2BIG, E2BIG),
        (.EACCES, EACCES),
        (.EADDRINUSE, EADDRINUSE),
        (.EADDRNOTAVAIL, EADDRNOTAVAIL),
        (.EAFNOSUPPORT, EAFNOSUPPORT),
        (.EAGAIN, EAGAIN),
        (.EALREADY, EALREADY),
        (.EBADF, EBADF),
        (.EBADMSG, EBADMSG),
        (.EBUSY, EBUSY),
        (.ECANCELED, ECANCELED),
        (.ECHILD, ECHILD),
        (.ECONNABORTED, ECONNABORTED),
        (.ECONNREFUSED, ECONNREFUSED),
        (.ECONNRESET, ECONNRESET),
        (.EDEADLK, EDEADLK),
        (.EDESTADDRREQ, EDESTADDRREQ),
        (.EDOM, EDOM),
        (.EDQUOT, EDQUOT),
        (.EEXIST, EEXIST),
        (.EFAULT, EFAULT),
        (.EFBIG, EFBIG),
        (.EHOSTUNREACH, EHOSTUNREACH),
        (.EIDRM, EIDRM),
        (.EILSEQ, EILSEQ),
        (.EINPROGRESS, EINPROGRESS),
        (.EINTR, EINTR),
        (.EINVAL, EINVAL),
        (.EIO, EIO),
        (.EISCONN, EISCONN),
        (.EISDIR, EISDIR),
        (.ELOOP, ELOOP),
        (.EMFILE, EMFILE),
        (.EMLINK, EMLINK),
        (.EMSGSIZE, EMSGSIZE),
        (.EMULTIHOP, EMULTIHOP),
        (.ENAMETOOLONG, ENAMETOOLONG),
        (.ENETDOWN, ENETDOWN),
        (.ENETRESET, ENETRESET),
        (.ENETUNREACH, ENETUNREACH),
        (.ENFILE, ENFILE),
        (.ENOBUFS, ENOBUFS),
        (.ENODEV, ENODEV),
        (.ENOENT, ENOENT),
        (.ENOEXEC, ENOEXEC),
        (.ENOLCK, ENOLCK),
        (.ENOLINK, ENOLINK),
        (.ENOMEM, ENOMEM),
        (.ENOMSG, ENOMSG),
        (.ENOPROTOOPT, ENOPROTOOPT),
        (.ENOSPC, ENOSPC),
        (.ENOSYS, ENOSYS),
        (.ENOTCONN, ENOTCONN),
        (.ENOTDIR, ENOTDIR),
        (.ENOTEMPTY, ENOTEMPTY),
        (.ENOTRECOVERABLE, ENOTRECOVERABLE),
        (.ENOTSOCK, ENOTSOCK),
        (.ENOTSUP, ENOTSUP),
        (.ENOTTY, ENOTTY),
        (.ENXIO, ENXIO),
        (.EOPNOTSUPP, EOPNOTSUPP),
        (.EOVERFLOW, EOVERFLOW),
        (.EOWNERDEAD, EOWNERDEAD),
        (.EPERM, EPERM),
        (.EPIPE, EPIPE),
        (.EPROTO, EPROTO),
        (.EPROTONOSUPPORT, EPROTONOSUPPORT),
        (.EPROTOTYPE, EPROTOTYPE),
        (.ERANGE, ERANGE),
        (.EROFS, EROFS),
        (.ESOCKTNOSUPPORT, ESOCKTNOSUPPORT),
        (.ESPIPE, ESPIPE),
        (.ESRCH, ESRCH),
        (.ESTALE, ESTALE),
        (.ETIMEDOUT, ETIMEDOUT),
        (.ETXTBSY, ETXTBSY),
        (.EWOULDBLOCK, EWOULDBLOCK),
        (.EXDEV, EXDEV),
    ]
}

extension `Error.Code Tests` {
    @Test(arguments: `Error.Code Tests`.standard)
    func `a name of the standard has the C library's number`(code: Error::Error.Code, number: Int32) {
        #expect(code.posix == number)
    }

    @Test(arguments: `Error.Code Tests`.standard)
    func `a name of the standard has a message`(code: Error::Error.Code, number: Int32) throws {
        let message = try #require(code.posixMessage)
        #expect(!message.isEmpty)
        #expect(!message.hasPrefix("Unknown error"))
    }

    @Test
    func `only the names the standard lets share a number share one`() {
        let shared = Dictionary(grouping: `Error.Code Tests`.standard, by: \.number).filter { $0.value.count > 1 }
        #if os(Linux)
            #expect(Set(shared.keys) == [EAGAIN, EOPNOTSUPP])
            #expect(Error::Error.Code.ENOTSUP == .EOPNOTSUPP)
        #else
            #expect(Set(shared.keys) == [EAGAIN])
            #expect(Error::Error.Code.ENOTSUP != .EOPNOTSUPP)
        #endif
        #expect(shared.values.allSatisfy { $0.count == 2 })
        #expect(Error::Error.Code.EAGAIN == .EWOULDBLOCK)
    }
}
