extension ISO.`9945`.Kernel.Directory.Working {

    public enum Error: Swift::Error, Sendable {

        case path(Path.Resolution.Error)

        case platform(Error::Error)

        case invalidBuffer
    }
}

extension ISO.`9945`.Kernel.Directory.Working.Error: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.path(let l), .path(let r)): return l == r
        case (.platform(let l), .platform(let r)): return l == r
        case (.invalidBuffer, .invalidBuffer): return true
        default: return false
        }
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
