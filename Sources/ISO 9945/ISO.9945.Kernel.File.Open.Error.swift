extension ISO.`9945`.Kernel.File.Open {
    public enum Error: Swift::Error, Sendable, Hashable {
        case path(Path.Resolution.Error)
        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)
        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Open.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .path(let e): return "path: \(e)"
        case .handle(let e): return "handle: \(e)"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Open.Error {

        @_spi(Syscall)
        @inlinable
        public init(code: Error::Error.Code) {
            if let e = Path.Resolution.Error(code: code) {
                self = .path(e)
                return
            }
            if let e = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                self = .handle(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }

    extension ISO.`9945`.Kernel.File.Open.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .path(let error): error.code
            case .handle(let error): error.code
            case .platform(let error): error.code
            }
        }
    }

#endif
