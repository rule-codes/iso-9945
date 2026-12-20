extension ISO.`9945`.Kernel.IO.Blocking {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case wouldBlock
    }
}

extension ISO.`9945`.Kernel.IO.Blocking.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .wouldBlock:
            return "operation would block"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.IO.Blocking.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .wouldBlock:
                return .EAGAIN
            }
        }
    }

    extension ISO.`9945`.Kernel.IO.Blocking.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            guard code == .EAGAIN || code == .EWOULDBLOCK else {
                return nil
            }
            self = .wouldBlock
        }
    }

#endif
