extension ISO.`9945`.Kernel.File.Flush {

    public enum Error: Swift::Error, Equatable {

        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Flush.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .handle(let e): return "handle: \(e)"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Flush.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .handle(let e): return e.code
            case .platform(let e): return e.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.File.Flush.Error: Swift.Hashable {}
