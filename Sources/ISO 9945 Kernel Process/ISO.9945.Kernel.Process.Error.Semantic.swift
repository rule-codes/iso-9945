internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process.Error {

    public enum Semantic: Sendable {

        case resourceLimit

        case noPermission

        case noSuchProcess

        case interrupted

        case invalidArgument
    }
}
