extension ISO.`9945`.Kernel.File.Delete {

    public enum Error: Swift::Error, Equatable {

        case notFound

        case permission

        case notPermitted

        case isDirectory

        case notDirectory

        case readOnly

        case busy

        case loop

        case nameTooLong

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Delete.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .notFound: return "file not found"
        case .permission: return "permission denied"
        case .notPermitted: return "operation not permitted"
        case .isDirectory: return "is a directory"
        case .notDirectory: return "path component is not a directory"
        case .readOnly: return "read-only filesystem"
        case .busy: return "file busy"
        case .loop: return "too many symbolic links"
        case .nameTooLong: return "path name too long"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Delete.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .notFound: .ENOENT
            case .permission: .EACCES
            case .notPermitted: .EPERM
            case .isDirectory: .EISDIR
            case .notDirectory: .ENOTDIR
            case .readOnly: .EROFS
            case .busy: .EBUSY
            case .loop: .ELOOP
            case .nameTooLong: .ENAMETOOLONG
            case .platform(let error): error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.File.Delete.Error: Swift.Hashable {}
