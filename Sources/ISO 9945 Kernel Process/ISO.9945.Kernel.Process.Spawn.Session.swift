extension ISO.`9945`.Kernel.Process.Spawn {

    public enum Session: Sendable, Equatable, Hashable {

        case inherited

        case new
    }
}
