internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process.Wait {

    public enum Selector: Sendable, Equatable {

        case any

        case process(ISO.`9945`.Kernel.Process.ID)

        case group(ISO.`9945`.Kernel.Process.Group.ID)

        case current
    }
}

extension ISO.`9945`.Kernel.Process.Wait.Selector: Swift.Hashable {}
