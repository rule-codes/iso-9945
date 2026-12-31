internal import ISO_9945_C_Library
#if canImport(Darwin)
    internal import ISO_9945_Process_Shims
#endif

extension ISO.`9945`.Kernel.Process.Fork {

    public enum Result: Sendable, Equatable {

        case child

        case parent(child: ISO.`9945`.Kernel.Process.ID)
    }
}

extension ISO.`9945`.Kernel.Process.Fork.Result: Swift.Hashable {}
