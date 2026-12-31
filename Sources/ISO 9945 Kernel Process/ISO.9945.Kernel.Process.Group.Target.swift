internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process.Group {

    public enum Target: Sendable, Equatable {

        case same

        case id(ISO.`9945`.Kernel.Process.Group.ID)
    }
}

extension ISO.`9945`.Kernel.Process.Group.Target: Swift.Hashable {}
