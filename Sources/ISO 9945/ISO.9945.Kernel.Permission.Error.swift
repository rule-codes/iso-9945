extension ISO.`9945`.Kernel.Permission {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case forbidden

        case notPermitted

        case readOnlyFilesystem
    }
}

extension ISO.`9945`.Kernel.Permission.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .forbidden:
            return "permission denied"

        case .notPermitted:
            return "operation not permitted"

        case .readOnlyFilesystem:
            return "read-only filesystem"
        }
    }
}
