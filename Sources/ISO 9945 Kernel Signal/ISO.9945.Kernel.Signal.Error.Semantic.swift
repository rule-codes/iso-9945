internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Signal.Error {

    public enum Semantic: Sendable {

        case invalidSignal

        case noPermission

        case noSuchProcess

        case interrupted
    }
}
