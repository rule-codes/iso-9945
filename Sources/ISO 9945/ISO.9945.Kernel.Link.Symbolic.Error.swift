extension ISO.`9945`.Kernel.Link.Symbolic {

    public enum Error: Swift::Error, Equatable {

        case notFound

        case permission

        case notPermitted

        case exists

        case notDirectory

        case readOnly

        case noSpace

        case loop

        case nameTooLong

        case notSymbolicLink

        case bufferTooSmall

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.Link.Symbolic.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .notFound: return "path not found"
        case .permission: return "permission denied"
        case .notPermitted: return "operation not permitted"
        case .exists: return "path already exists"
        case .notDirectory: return "path component is not a directory"
        case .readOnly: return "read-only filesystem"
        case .noSpace: return "no space left on device"
        case .loop: return "too many symbolic links"
        case .nameTooLong: return "path name too long"
        case .notSymbolicLink: return "not a symbolic link"
        case .bufferTooSmall: return "buffer too small"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Link.Symbolic.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .notFound: .ENOENT
            case .permission: .EACCES
            case .notPermitted: .EPERM
            case .exists: .EEXIST
            case .notDirectory: .ENOTDIR
            case .readOnly: .EROFS
            case .noSpace: .ENOSPC
            case .loop: .ELOOP
            case .nameTooLong: .ENAMETOOLONG
            case .notSymbolicLink: .EINVAL
            case .bufferTooSmall: .ERANGE
            case .platform(let error): error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.Link.Symbolic.Error: Swift.Hashable {}
