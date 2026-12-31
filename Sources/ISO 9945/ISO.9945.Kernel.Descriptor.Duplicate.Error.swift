extension ISO.`9945`.Kernel.Descriptor.Duplicate {

    public enum Error: Swift::Error, Equatable {

        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)

        case tooManyOpen

        case platform(Error::Error)
    }
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Descriptor.Duplicate.Error {

        @inlinable
        public var code: Error::Error.Code {
            switch self {
            case .handle(let validity):
                return validity.code

            case .tooManyOpen:
                return .EMFILE

            case .platform(let error):
                return error.code
            }
        }
    }

#endif

extension ISO.`9945`.Kernel.Descriptor.Duplicate.Error: Swift.Hashable {}
