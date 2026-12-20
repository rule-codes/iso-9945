internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process {

    public enum Kill {}
}

extension ISO.`9945`.Kernel.Process.Kill {

    public static func kill(
        _ process: ISO.`9945`.Kernel.Process.ID,
        _ signal: ISO.`9945`.Kernel.Signal.Number
    ) throws(ISO.`9945`.Kernel.Process.Error) {
        let rc = ISO_9945_C_Library::kill(Int32(process), Int32(signal))

        if rc == -1 {
            throw .kill(Error::Error.Code.captureErrno())
        }
    }

    public static func exists(_ process: ISO.`9945`.Kernel.Process.ID) -> Bool {
        let rc = ISO_9945_C_Library::kill(Int32(process), 0)
        return rc == 0 || errno == EPERM
    }
}
