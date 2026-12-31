extension ISO.`9945`.Kernel.File.Chown.Error {

    public enum Path: Swift::Error, Equatable {
        case notFound
        case tooLong
        case loop
    }
}
