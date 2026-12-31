extension ISO.`9945`.Kernel.Directory.Remove {

    public enum Error: Swift::Error, Equatable {

        case notFound

        case permission

        case notPermitted

        case notEmpty

        case notDirectory

        case busy

        case readOnly

        case loop

        case nameTooLong

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.Directory.Remove.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .notFound: return "directory not found"
        case .permission: return "permission denied"
        case .notPermitted: return "operation not permitted"
        case .notEmpty: return "directory not empty"
        case .notDirectory: return "not a directory"
        case .busy: return "directory busy"
        case .readOnly: return "read-only filesystem"
        case .loop: return "too many symbolic links"
        case .nameTooLong: return "path name too long"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Directory.Remove.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .notFound: .ENOENT
            case .permission: .EACCES
            case .notPermitted: .EPERM
            case .notEmpty: .ENOTEMPTY
            case .notDirectory: .ENOTDIR
            case .busy: .EBUSY
            case .readOnly: .EROFS
            case .loop: .ELOOP
            case .nameTooLong: .ENAMETOOLONG
            case .platform(let error): error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.Directory.Remove.Error: Swift.Hashable {}
