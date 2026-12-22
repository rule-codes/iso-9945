extension ISO.`9945`.Kernel.File.Attributes {

    public enum Error: Swift::Error, Sendable, Equatable {

        case path(Path)

        case permission(Permission)

        case io(IO)

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Attributes.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .path(let pathError):
            return "file attributes path error: " + Swift::String(describing: pathError)

        case .permission(let permError):
            return "file attributes permission error: " + Swift::String(describing: permError)

        case .io(let ioError):
            return "file attributes I/O error: " + Swift::String(describing: ioError)

        case .platform(let e):
            return "file attributes error: " + Swift::String(describing: e)
        }
    }
}
