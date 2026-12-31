extension ISO.`9945`.Kernel.Group.Database {

    public enum Error: Swift::Error, Equatable {
        case lookup(Error::Error.Code)
    }
}

extension ISO.`9945`.Kernel.Group.Database.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .lookup(let code):
            return "group database lookup failed: " + Swift::String(describing: code)
        }
    }
}

extension ISO.`9945`.Kernel.Group.Database.Error: Swift.Hashable {}
