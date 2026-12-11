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
            let rc = Darwin.kill(process.rawValue, Int32(signal))
        #elseif canImport(Glibc)
            let rc = Glibc.kill(process.rawValue, Int32(signal))
        #elseif canImport(Musl)
            let rc = Musl.kill(process.rawValue, Int32(signal))
        #endif

        if rc == -1 {
            throw .kill(Error::Error.Code.captureErrno())
        }
    }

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
