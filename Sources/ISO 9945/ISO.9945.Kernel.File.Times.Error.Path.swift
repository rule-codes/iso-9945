extension ISO.`9945`.Kernel.File.Times.Error {

    public enum Path: Swift::Error, Equatable {
        case notFound
        case tooLong
        case loop
    }
}
