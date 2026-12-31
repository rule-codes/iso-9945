extension ISO.`9945`.Kernel.File.Attributes.Error {

    public enum Path: Swift::Error, Equatable {
        case notFound
        case tooLong
        case loop
    }
}
