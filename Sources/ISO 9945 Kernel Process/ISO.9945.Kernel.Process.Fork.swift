internal import ISO_9945_C_Library
#if canImport(Darwin)
    internal import ISO_9945_Process_Shims
#endif

extension ISO.`9945`.Kernel.Process {

    public enum Fork {}
}

extension ISO.`9945`.Kernel.Process.Fork {

    public static func fork() throws(ISO.`9945`.Kernel.Process.Error) -> Result {
        #if canImport(Darwin)
            let pid = swift_fork()
        #elseif canImport(Glibc)
            let pid = Glibc.fork()
        #elseif canImport(Musl)
            let pid = Musl.fork()
        #endif

        return try Result(pid)
    }
}

extension ISO.`9945`.Kernel.Process.Fork.Result {

    internal init(_ pid: pid_t) throws(ISO.`9945`.Kernel.Process.Error) {
        switch pid {
        case -1:
            throw .fork(Error::Error.Code.captureErrno())

        case 0:
            self = .child

        default:
            self = .parent(child: ISO.`9945`.Kernel.Process.ID(pid))
        }
    }
}
