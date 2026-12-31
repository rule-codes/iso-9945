extension ISO.`9945`.Kernel.File.Times {

    public enum Error: Swift::Error, Equatable {

        case path(Path)

        case permission(Permission)

        case io(IO)

        case unrepresentable

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Times.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .path(let pathError):
            return "file times path error: \(pathError)"

        case .permission(let permError):
            return "file times permission error: \(permError)"

        case .io(let ioError):
            return "file times I/O error: \(ioError)"

        case .unrepresentable:
            return "file times error: requested time is not representable as this platform's time_t"

        case .platform(let e):
            return "file times error: \(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Times.Error {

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
            case .unrepresentable: .EOVERFLOW
            case .platform(let error): error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.File.Times.Error: Swift.Hashable {}
