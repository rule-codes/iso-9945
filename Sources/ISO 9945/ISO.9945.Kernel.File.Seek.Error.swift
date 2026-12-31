extension ISO.`9945`.Kernel.File.Seek {

    public enum Error: Swift::Error, Equatable {

        case invalidDescriptor

        case invalidSeek

        case notSeekable

        case overflow

        case platform(code: Error::Error.Code)
    }
}

extension ISO.`9945`.Kernel.File.Seek.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .invalidDescriptor:
            return "Invalid file descriptor"

        case .invalidSeek:
            return
                "Invalid seek request (unrecognized whence, negative resulting offset, or offset beyond the device's maximum)"

        case .notSeekable:
            return "File descriptor is not seekable (pipe, socket, or FIFO)"

        case .overflow:
            return "Resulting offset would overflow"

        case .platform(let code):
            return "Seek failed: \(code)"
        }
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.File.Seek.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .invalidDescriptor: .EBADF
            case .invalidSeek: .EINVAL
            case .notSeekable: .ESPIPE
            case .overflow: .EOVERFLOW
            case .platform(let code): code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.File.Seek.Error: Swift.Hashable {}
