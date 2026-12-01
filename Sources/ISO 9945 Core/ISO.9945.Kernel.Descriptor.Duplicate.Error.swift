extension ISO.`9945`.Kernel.Descriptor.Duplicate {

    public enum Error: Swift::Error, Sendable, Equatable {

        case handle(ISO.`9945`.Kernel.Descriptor.Validity.Error)

        case tooManyOpen

        case platform(Error::Error)
    }
}
