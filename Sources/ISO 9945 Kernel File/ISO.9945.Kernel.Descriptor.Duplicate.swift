#if File
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Descriptor.Duplicate {

        package static func duplicate(fd: Int32) throws(Error) -> Int32 {
            let result = ISO_9945_C_Library::dup(fd)

            guard result >= 0 else {
                throw Error.current()
            }
            return result
        }

        @_spi(Syscall)
        public static func duplicate(
            fd: Int32,
            toFd newFd: Int32
        ) throws(Error) {
            let result = ISO_9945_C_Library::dup2(fd, newFd)

            guard result >= 0 else {
                throw Error.current()
            }
        }
    }

    extension ISO.`9945`.Kernel.Descriptor.Duplicate {

        public static func duplicate(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error) -> ISO.`9945`.Kernel.Descriptor {
            let rawNew = try duplicate(fd: descriptor._rawValue)
            return ISO.`9945`.Kernel.Descriptor(_rawValue: rawNew)
        }

        public static func duplicate(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            to newDescriptor: inout ISO.`9945`.Kernel.Descriptor
        ) throws(Error) {
            try duplicate(fd: descriptor._rawValue, toFd: newDescriptor._rawValue)

        }
    }

    extension ISO.`9945`.Kernel.Descriptor.Duplicate {

        public static func duplicate(
            _ lent: ISO.`9945`.Kernel.Descriptor.Lent,
            minimum: Int32
        ) throws(Error) -> ISO.`9945`.Kernel.Descriptor {
            let result = ISO_9945_C_Library::fcntl(lent.number, F_DUPFD_CLOEXEC, minimum)
            guard result >= 0 else {
                throw Error.current()
            }
            return ISO.`9945`.Kernel.Descriptor(_rawValue: result)
        }
    }

    extension ISO.`9945`.Kernel.Descriptor.Duplicate.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            switch code {
            case .EBADF:
                return .handle(.invalid)

            case .EMFILE:
                return .tooManyOpen

            default:
                return .platform(Error::Error(code: code))
            }
        }
    }

    extension ISO.`9945`.Kernel.Descriptor.Duplicate.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .handle(let e):
                return "handle: \(e)"

            case .tooManyOpen:
                return "Too many file descriptors open"

            case .platform(let e):
                return "\(e)"
            }
        }
    }
#endif
