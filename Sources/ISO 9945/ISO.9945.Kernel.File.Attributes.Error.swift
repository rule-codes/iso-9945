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
        case .path(.notFound):
            return "file attributes path error: notFound"

        case .path(.tooLong):
            return "file attributes path error: tooLong"

        case .path(.loop):
            return "file attributes path error: loop"

        case .permission(.forbidden):
            return "file attributes permission error: forbidden"

        case .permission(.notPermitted):
            return "file attributes permission error: notPermitted"

        case .permission(.readOnlyFilesystem):
            return "file attributes permission error: readOnlyFilesystem"

        case .io(.hardware):
            return "file attributes I/O error: hardware"

        case .platform(let e):
            return "file attributes error: " + Swift::String(describing: e)
        }
    }
}
