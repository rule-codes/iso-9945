#if Lock
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library
    internal import Standard_Library_Extensions

    extension ISO.`9945`.Kernel.Lock {
        package static func lock(
            fd: Int32,
            range: ISO.`9945`.Kernel.Lock.Range,
            kind: ISO.`9945`.Kernel.Lock.Kind
        ) throws(ISO.`9945`.Kernel.Lock.Error) {
            try apply(F_SETLKW, to: fd, record: record(kind.type, over: range))
        }

        package static func unlock(
            fd: Int32,
            range: ISO.`9945`.Kernel.Lock.Range
        ) throws(ISO.`9945`.Kernel.Lock.Error) {
            try apply(F_SETLK, to: fd, record: record(Int32(truncatingIfNeeded: F_UNLCK), over: range))
        }

        static func apply(
            _ command: Int32,
            to fd: Int32,
            record: flock?
        ) throws(ISO.`9945`.Kernel.Lock.Error) {
            guard var record else { return }
            guard unsafe fcntl(fd, command, &record) != -1 else {
                throw ISO.`9945`.Kernel.Lock.Error(Error::Error.Code.captureErrno())
            }
        }

        static func record(
            _ type: Int32,
            over range: ISO.`9945`.Kernel.Lock.Range
        ) throws(ISO.`9945`.Kernel.Lock.Error) -> flock? {
            var record = flock()
            record.l_type = Int16(truncatingIfNeeded: type)
            record.l_whence = Int16(truncatingIfNeeded: SEEK_SET)
            guard case .bytes(let start, let end) = range else { return record }
            guard try start.underlying.precedes(end.underlying, else: Self.Error.invalidRange) else { return nil }
            let (length, overflow) = end.underlying.subtractingReportingOverflow(start.underlying)
            guard !overflow else {
                throw .invalidRange(start: start.underlying, end: end.underlying)
            }
            record.l_start = off_t(start.underlying)
            record.l_len = off_t(length)
            return record
        }
    }

    extension ISO.`9945`.Kernel.Lock.Kind {
        var type: Int32 {
            switch self {
            case .shared: Int32(truncatingIfNeeded: F_RDLCK)
            case .exclusive: Int32(truncatingIfNeeded: F_WRLCK)
            }
        }
    }

    extension ISO.`9945`.Kernel.Lock {

        public static func lock(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            range: ISO.`9945`.Kernel.Lock.Range,
            kind: ISO.`9945`.Kernel.Lock.Kind
        ) throws(ISO.`9945`.Kernel.Lock.Error) {
            try lock(fd: descriptor._rawValue, range: range, kind: kind)
        }

        public static func unlock(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            range: ISO.`9945`.Kernel.Lock.Range
        ) throws(ISO.`9945`.Kernel.Lock.Error) {
            try unlock(fd: descriptor._rawValue, range: range)
        }
    }

    extension ISO.`9945`.Kernel.Lock.Error {

        init(_ code: Error::Error.Code) {
            switch code {
            case .posix(let errno):
                switch errno {
                case EDEADLK:
                    self = .deadlock

                case ENOLCK:
                    self = .unavailable

                case EINTR:
                    self = .interrupted

                case EAGAIN, EACCES:

                    self = .contention

                default:

                    self = .platform(code: code)
                }

            case .win32:
                self = .platform(code: code)
            }
        }
    }
#endif
