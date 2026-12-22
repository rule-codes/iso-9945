internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process {

    public enum Wait {}
}

extension ISO.`9945`.Kernel.Process.Wait {

    public static func wait(
        _ selector: Selector,
        options: Options = []
    ) throws(ISO.`9945`.Kernel.Process.Error) -> Result? {
        let pid: pid_t
        switch selector {
        case .any:
            pid = -1

        case .process(let id):
            pid = Int32(id)

        case .group(let pgid):

            guard pgid.underlying != pid_t.min else {
                throw .wait(.posix(EINVAL))
            }
            pid = -pgid.underlying

        case .current:
            pid = 0
        }

        var status: Int32 = 0
        let result = unsafe waitpid(pid, &status, Int32(options))

        if result == -1 {
            throw .wait(Error::Error.Code.captureErrno())
        }

        if result == 0 {
            return nil
        }

        return Result(
            pid: ISO.`9945`.Kernel.Process.ID(result),
            status: ISO.`9945`.Kernel.Process.Status(rawValue: status)
        )
    }
}

extension ISO.`9945`.Kernel.Process.Wait {

    @discardableResult
    public static func exit(
        of process: ISO.`9945`.Kernel.Process.ID,
        options: Options = []
    ) throws(ISO.`9945`.Kernel.Process.Error) -> Bool {
        var exited: Int32 = 0
        guard unsafe swift_waitid_exited(Int32(process), Int32(options), &exited) == 0 else {
            throw .wait(Error::Error.Code.captureErrno())
        }
        return exited != 0
    }
}
