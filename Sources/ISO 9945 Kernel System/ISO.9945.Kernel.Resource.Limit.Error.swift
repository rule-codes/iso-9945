extension ISO.`9945`.Kernel.Resource.Limit {

    public enum Error: Swift::Error, Equatable {

        case invalid

        case permission

        case platform(Error::Error)
    }
}

extension ISO.`9945`.Kernel.Resource.Limit.Error {

    internal init(code: Error::Error.Code) {
        switch code {
        case .EINVAL: self = .invalid
        case .EPERM: self = .permission
        default: self = .platform(Error::Error(code: code))
        }
    }
}

extension ISO.`9945`.Kernel.Resource.Limit.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .invalid: return "invalid resource limit"
        case .permission: return "permission denied"
        case .platform(let e): return "\(e)"
        }
    }
}

extension ISO.`9945`.Kernel.Resource.Limit.Error: Swift.Hashable {}
