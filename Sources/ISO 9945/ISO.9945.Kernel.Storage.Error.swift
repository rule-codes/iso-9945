extension ISO.`9945`.Kernel.Storage {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case exhausted

        case quota
    }
}

extension ISO.`9945`.Kernel.Storage.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .exhausted:
            return "no space left on device"

        case .quota:
            return "disk quota exceeded"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Storage.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .exhausted:
                return .ENOSPC

            case .quota:
                return .EDQUOT
            }
        }
    }

    extension ISO.`9945`.Kernel.Storage.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            switch code {
            case .ENOSPC:
                self = .exhausted

            case _ where code == .EDQUOT:
                self = .quota

            default:
                return nil
            }
        }
    }

#endif
