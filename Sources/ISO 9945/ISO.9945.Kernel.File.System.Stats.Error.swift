extension ISO.`9945`.Kernel.File.System.Stats {

    public enum Error: Swift::Error, Equatable {
        case path(Path.Resolution.Error)
        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)
        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.System.Stats.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .path(let e): return "path: \(e)"
        case .handle(let e): return "handle: \(e)"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.System.Stats.Error {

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

#endif

extension ISO.`9945`.Kernel.File.System.Stats.Error: Swift.Hashable {}
