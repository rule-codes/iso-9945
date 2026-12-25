extension ISO.`9945`.Kernel.Close {
    public enum Error: Swift::Error, Sendable {
        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)
        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.Close.Error: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.handle(let l), .handle(let r)): return l == r
        case (.platform(let l), .platform(let r)): return l == r
        default: return false
        }
    }
}

extension ISO.`9945`.Kernel.Close.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .handle(let e): return "handle: \(e)"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Close.Error {

        @inlinable
        public init(code: Error::Error.Code) {
            if let e = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                self = .handle(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }

    extension ISO.`9945`.Kernel.Close.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .handle(let error): error.code
            case .platform(let error): error.code
            }
        }
    }

#endif
