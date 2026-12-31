internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.User.Login {

    public enum Error: Swift::Error, Equatable {
        case lookup(Error::Error.Code)
    }
}

extension ISO.`9945`.Kernel.User.Login.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .lookup(let code):
            return "login name lookup failed: " + Swift::String(describing: code)
        }
    }
}

extension ISO.`9945`.Kernel.User.Login.Error: Swift.Hashable {}
