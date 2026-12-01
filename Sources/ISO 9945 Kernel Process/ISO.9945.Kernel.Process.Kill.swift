#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Process {

    public enum Kill {}
}

extension ISO.`9945`.Kernel.Process.Kill {

    public static func kill(
        _ process: ISO.`9945`.Kernel.Process.ID,
        _ signal: ISO.`9945`.Kernel.Signal.Number
    ) throws(ISO.`9945`.Kernel.Process.Error) {
        #if canImport(Darwin)
            let rc = Darwin.kill(process.rawValue, signal.rawValue)
        #elseif canImport(Glibc)
            let rc = Glibc.kill(process.rawValue, signal.rawValue)
        #elseif canImport(Musl)
            let rc = Musl.kill(process.rawValue, signal.rawValue)
        #endif

        if rc == -1 {
            throw .kill(Error::Error.Code.captureErrno())
        }
    }

    /// Whether `process` names a process that exists, by sending it the null signal: POSIX's `kill()` with signal 0
    /// checks the process ID and sends nothing.
    ///
    /// A process that exists but that this one may not signal still exists (`EPERM`); only `ESRCH`, no such process,
    /// gives `false`.
    public static func exists(_ process: ISO.`9945`.Kernel.Process.ID) -> Bool {
        #if canImport(Darwin)
            let rc = Darwin.kill(process.rawValue, 0)
        #elseif canImport(Glibc)
            let rc = Glibc.kill(process.rawValue, 0)
        #elseif canImport(Musl)
            let rc = Musl.kill(process.rawValue, 0)
        #endif
        return rc == 0 || errno == EPERM
    }
}
