extension ISO.`9945`.Kernel.IO {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case broken

        case reset

        case hardware

        case illegalSeek

        case deviceUnsupported

        case deviceUnavailable

        case unsupported
    }
}

extension ISO.`9945`.Kernel.IO.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .broken:
            return "broken pipe"

        case .reset:
            return "connection reset"

        case .hardware:
            return "I/O error"

        case .illegalSeek:
            return "illegal seek"

        case .deviceUnsupported:
            return "operation not supported by device"

        case .deviceUnavailable:
            return "device unavailable"

        case .unsupported:
            return "operation not supported"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.IO.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .broken:
                return .EPIPE

            case .reset:
                return .ECONNRESET

            case .hardware:
                return .EIO

            case .illegalSeek:
                return .ESPIPE

            case .deviceUnsupported:
                return .ENODEV

            case .deviceUnavailable:
                return .ENXIO

            case .unsupported:
                return .ENOTSUP
            }
        }
    }

    extension ISO.`9945`.Kernel.IO.Error {

        @inlinable
        public init?(code: Error::Error.Code) {
            switch code {
            case .EPIPE:
                self = .broken

            case _ where code == .ECONNRESET:
                self = .reset

            case .EIO:
                self = .hardware

            case .ESPIPE:
                self = .illegalSeek

            case .ENODEV:
                self = .deviceUnsupported

            case .ENXIO:
                self = .deviceUnavailable

            case _ where code == .ENOTSUP:
                self = .unsupported

            default:
                return nil
            }
        }
    }

#endif
