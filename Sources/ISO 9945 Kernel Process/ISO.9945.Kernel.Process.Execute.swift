#if canImport(Darwin)
    internal import Darwin
    internal import ISO_9945_Process_Shims
#elseif canImport(Glibc)
    internal import Glibc
    internal import ISO_9945_Process_Shims
#elseif canImport(Musl)
    internal import Musl
    internal import ISO_9945_Process_Shims
#endif

extension ISO.`9945`.Kernel.Process {

    public enum Execute {}
}

extension ISO.`9945`.Kernel.Process.Execute {

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func execve(
        path: UnsafePointer<CChar>,
        argv: UnsafePointer<UnsafePointer<CChar>?>,
        envp: UnsafePointer<UnsafePointer<CChar>?>
    ) throws(ISO.`9945`.Kernel.Process.Error) {

        #if canImport(Darwin)
            _ = unsafe swift_execve(path, argv, envp)
        #elseif canImport(Glibc)
            _ = unsafe swift_execve(path, argv, envp)
        #elseif canImport(Musl)
            _ = unsafe swift_execve(path, argv, envp)
        #endif
        throw .execute(Error::Error.Code.captureErrno())
    }
}
