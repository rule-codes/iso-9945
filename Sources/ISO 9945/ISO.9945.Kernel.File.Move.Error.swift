extension ISO.`9945`.Kernel.File.Move {

    public enum Error: Swift::Error, Equatable {

        case notFound

        case permission

        case notPermitted

        case crossDevice

        case exists

        case notSupported

        case notEmpty

        case notDirectory

        case invalidArgument

        case isDirectory

        case readOnly

        case loop

        case nameTooLong

        case noSpace

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.File.Move.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .notFound: return "source path not found"
        case .permission: return "permission denied"
        case .notPermitted: return "operation not permitted"
        case .crossDevice: return "cross-device move not supported"
        case .exists: return "destination exists"
        case .notSupported: return "operation not supported by this file system"
        case .notEmpty: return "destination directory not empty"
        case .notDirectory: return "path component is not a directory"
        case .invalidArgument: return "invalid argument"
        case .isDirectory: return "cannot overwrite directory with file"
        case .readOnly: return "read-only filesystem"
        case .loop: return "too many symbolic links"
        case .nameTooLong: return "path name too long"
        case .noSpace: return "no space left on device"
        case .platform(let e): return "\(e)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Move.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .notFound: .ENOENT
            case .permission: .EACCES
            case .notPermitted: .EPERM
            case .crossDevice: .EXDEV
            case .exists: .EEXIST
            case .notSupported: .ENOTSUP
            case .notEmpty: .ENOTEMPTY
            case .notDirectory: .ENOTDIR
            case .invalidArgument: .EINVAL
            case .isDirectory: .EISDIR
            case .readOnly: .EROFS
            case .loop: .ELOOP
            case .nameTooLong: .ENAMETOOLONG
            case .noSpace: .ENOSPC
            case .platform(let error): error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.File.Move.Error: Swift.Hashable {}
