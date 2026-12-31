extension ISO.`9945`.Kernel.Link {

    public enum Error: Swift::Error, Equatable {

        case notFound

        case permission

        case notPermitted

        case exists

        case crossDevice

        case isDirectory

        case notDirectory

        case readOnly

        case tooManyLinks

        case noSpace

        case loop

        case nameTooLong

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.Link.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .notFound: return "source not found"
        case .permission: return "permission denied"
        case .notPermitted: return "operation not permitted"
        case .exists: return "link already exists"
        case .crossDevice: return "cross-device link not allowed"
        case .isDirectory: return "cannot link directories"
        case .notDirectory: return "path component is not a directory"
        case .readOnly: return "read-only filesystem"
        case .tooManyLinks: return "too many links to file"
        case .noSpace: return "no space left on device"
        case .loop: return "too many symbolic links"
        case .nameTooLong: return "path name too long"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Link.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .notFound: .ENOENT
            case .permission: .EACCES
            case .notPermitted: .EPERM
            case .exists: .EEXIST
            case .crossDevice: .EXDEV
            case .isDirectory: .EISDIR
            case .notDirectory: .ENOTDIR
            case .readOnly: .EROFS
            case .tooManyLinks: .EMLINK
            case .noSpace: .ENOSPC
            case .loop: .ELOOP
            case .nameTooLong: .ENAMETOOLONG
            case .platform(let error): error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.Link.Error: Swift.Hashable {}
