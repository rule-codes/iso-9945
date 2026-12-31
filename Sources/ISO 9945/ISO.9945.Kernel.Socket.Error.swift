extension ISO.`9945`.Kernel.Socket {

    public enum Error: Swift::Error, Equatable {

        case platform(Error::Error)

        case interrupted
    }
}

extension ISO.`9945`.Kernel.Socket.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .platform(let e): return "\(e)"
        case .interrupted: return "connect interrupted; attempt continues asynchronously"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Socket.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .platform(let e): return e.code
            case .interrupted: return Error::Error.Code.EINTR
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Error {

        @inlinable
        public init(code: Error::Error.Code) {
            self = .platform(Error::Error(code: code))
        }
    }

#endif

extension ISO.`9945`.Kernel.Socket.Error: Swift.Hashable {}
