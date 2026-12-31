#if Environment
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Environment {

        public enum Error: Swift::Error, Equatable {
            case permission(ISO.`9945`.Kernel.Permission.Error)
            case invalid(Invalid)
            case platform(Error::Error)
        }
    }

    extension ISO.`9945`.Kernel.Environment.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .permission(let e): return "permission: \(e)"
            case .invalid(let e): return "invalid: \(e)"
            case .platform(let e): return "\(e)"
            }
        }
    }

    extension ISO.`9945`.Kernel.Environment.Error {
        internal init(code: Error::Error.Code) {
            if let e = ISO.`9945`.Kernel.Permission.Error(code: code) {
                self = .permission(e)
                return
            }

            self = .platform(Error::Error(code: code))
        }

        internal static func current() -> Self {
            Self(code: .captureErrno())
        }
    }

    extension ISO.`9945`.Kernel.Environment.Error: Swift.Hashable {}
#endif
