extension ISO.`9945`.Kernel.Directory.Working {

    public enum Error: Swift::Error, Equatable {

        case path(Path.Resolution.Error)

        case platform(Error::Error)

        case invalidBuffer
    }
}

extension ISO.`9945`.Kernel.Directory.Working.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .path(let e): return "working directory: \(e)"
        case .platform(let e): return "working directory: \(e)"
        case .invalidBuffer: return "working directory: caller-supplied buffer is empty"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Directory.Working.Error {

        @usableFromInline
        internal init(code: Error::Error.Code) {
            if let e = Path.Resolution.Error(code: code) {
                self = .path(e)
                return
            }
            self = .platform(Error::Error(code: code))
        }
    }

#endif

extension ISO.`9945`.Kernel.Directory.Working.Error: Swift.Hashable {}
