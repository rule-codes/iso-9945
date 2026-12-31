extension ISO.`9945`.Kernel.File.Chown {

    public enum Error: Swift::Error, Equatable {

        case path(Path)

        case permission(Permission)

        case io(IO)

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Chown.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .path(.notFound):
            return "chown path error: notFound"

        case .path(.tooLong):
            return "chown path error: tooLong"

        case .path(.loop):
            return "chown path error: loop"

        case .permission(.forbidden):
            return "chown permission error: forbidden"

        case .permission(.notPermitted):
            return "chown permission error: notPermitted"

        case .permission(.readOnlyFilesystem):
            return "chown permission error: readOnlyFilesystem"

        case .io(.hardware):
            return "chown I/O error: hardware"

        case .platform(let e):
            return "chown error: \(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Chown.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .path(.notFound): .ENOENT
            case .path(.tooLong): .ENAMETOOLONG
            case .path(.loop): .ELOOP
            case .permission(.forbidden): .EACCES
            case .permission(.notPermitted): .EPERM
            case .permission(.readOnlyFilesystem): .EROFS
            case .io(.hardware): .EIO
            case .platform(let error): error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.File.Chown.Error: Swift.Hashable {}
