extension ISO.`9945`.Kernel.Socket.Shutdown {

    public enum Error: Swift::Error, Sendable, Equatable {

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.Socket.Shutdown.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Socket.Shutdown.Error {

        @usableFromInline
        internal init(code: Error::Error.Code) {
            self = .platform(Error::Error(code: code))
        }
    }

#endif
