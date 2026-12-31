internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process.Group {

    public enum Process: Sendable, Equatable {

        case current

        case id(ISO.`9945`.Kernel.Process.ID)
    }
}

extension ISO.`9945`.Kernel.Process.Group.Process: Swift.Hashable {}
