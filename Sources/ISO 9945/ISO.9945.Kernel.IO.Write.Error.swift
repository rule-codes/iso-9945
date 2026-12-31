extension ISO.`9945`.Kernel.IO.Write {

    public enum Error: Swift::Error, Equatable {
        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)
        case blocking(ISO.`9945`.Kernel.IO.Blocking.Error)
        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.IO.Write.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .handle(let e): return "handle: \(e)"
        case .blocking(let e): return "blocking: \(e)"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.IO.Write.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .handle(let e): return e.code
            case .blocking(let e): return e.code
            case .platform(let e): return e.code
            }
        }
    }

    extension ISO.`9945`.Kernel.IO.Write.Error {

        @usableFromInline
        internal init(code: Error::Error.Code) {
            if let e = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                self = .handle(e)
                return
            }
            if let e = ISO.`9945`.Kernel.IO.Blocking.Error(code: code) {
                self = .blocking(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }

#endif

extension ISO.`9945`.Kernel.IO.Write.Error: Swift.Hashable {}
