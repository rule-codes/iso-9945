extension ISO.`9945`.Kernel.IO.Blocking {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case wouldBlock
    }
}

extension ISO.`9945`.Kernel.IO.Blocking.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .wouldBlock:
            return "operation would block"
        }
    }
}
