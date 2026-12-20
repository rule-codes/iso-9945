extension ISO.`9945`.Kernel.Lock {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case contention

        case deadlock

        case unavailable

        case timedOut

        case interrupted

        case invalidRange(start: Int64, end: Int64)

        case platform(code: Error::Error.Code)
    }
}

extension ISO.`9945`.Kernel.Lock.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .contention: return "lock contention"
        case .deadlock: return "deadlock detected"
        case .unavailable: return "no locks available"
        case .timedOut: return "lock acquisition timed out"
        case .interrupted: return "lock wait interrupted by a signal"

        case .invalidRange(let start, let end):
            return "invalid lock range: start \(start), end \(end)"

        case .platform(let code): return "platform error \(code)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Lock.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            if code == Error::Error.Code.EAGAIN
                || code == Error::Error.Code.EACCES
            {

                self = .contention
            } else if code == Error::Error.Code.EDEADLK {
                self = .deadlock
            } else if code == Error::Error.Code.ENOLCK {
                self = .unavailable
            } else if code == Error::Error.Code.EINTR {
                self = .interrupted
            } else {
                return nil
            }
        }
    }

#endif
