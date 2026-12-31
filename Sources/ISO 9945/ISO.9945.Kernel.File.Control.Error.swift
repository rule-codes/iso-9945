extension ISO.`9945`.Kernel.File.Control {
    public enum Error: Swift::Error, Equatable {
        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)
        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Control.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .handle(let e): return "handle: \(e)"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Control.Error {

        @usableFromInline
        internal init(code: Error::Error.Code) {
            if let e = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                self = .handle(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }

#endif

extension ISO.`9945`.Kernel.File.Control.Error: Swift.Hashable {}
