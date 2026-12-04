extension ISO.`9945`.Kernel.Process.Spawn {

    /// Whether the new process starts with the caller's signal state or with the default one.
    public enum Isolation: Sendable, Equatable {

        /// The child keeps the caller's signal mask and the dispositions `posix_spawn` keeps.
        case inherited

        /// Every signal but `SIGKILL` and `SIGSTOP` has its default action and none is blocked (`POSIX_SPAWN_SETSIGDEF`, `POSIX_SPAWN_SETSIGMASK`); on Darwin, descriptors also close by default (`POSIX_SPAWN_CLOEXEC_DEFAULT`).
        case isolated
    }
}
