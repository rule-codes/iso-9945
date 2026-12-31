extension ISO.`9945`.Kernel.File.Attributes.Error {

    public enum Permission: Swift::Error, Equatable {
        case forbidden
        case notPermitted
        case readOnlyFilesystem
    }
}
