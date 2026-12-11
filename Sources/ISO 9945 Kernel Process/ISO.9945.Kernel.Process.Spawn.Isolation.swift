extension ISO.`9945`.Kernel.Process.Spawn {

    public enum Isolation: Sendable, Equatable {

        case inherited

        case isolated
    }
}
