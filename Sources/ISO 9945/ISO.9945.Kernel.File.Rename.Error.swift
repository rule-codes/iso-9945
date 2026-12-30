#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD)
    extension ISO.`9945`.Kernel.File.Rename {

        public enum Error: Swift::Error, Sendable, Equatable, Hashable {

            case exists

            case notSupported(Error::Error.Code)

            case permission(Error::Error.Code)

            case platform(Error::Error.Code)
        }
    }

    extension ISO.`9945`.Kernel.File.Rename.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .exists: .EEXIST
            case .notSupported(let code), .permission(let code), .platform(let code): code
            }
        }
    }

    extension ISO.`9945`.Kernel.File.Rename.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .exists:
                return "rename failed: destination exists"

            case .notSupported(let code):
                return "rename operation not supported (\(code))"

            case .permission(let code):
                return "rename permission denied (\(code))"

            case .platform(let code):
                return "rename failed (\(code))"
            }
        }
    }

#endif
