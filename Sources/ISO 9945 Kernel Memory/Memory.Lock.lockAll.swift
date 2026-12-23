internal import ISO_9945_C_Library
import Memory

extension Memory.Lock {

    public static func lockAll(flags: Int32) throws(Error) {
        guard mlockall(flags) == 0 else {
            throw .lockAll(.captureErrno())
        }
    }

    public static func unlockAll() throws(Error) {
        guard munlockall() == 0 else {
            throw .unlockAll(.captureErrno())
        }
    }
}
