internal import ISO_9945_C_Library
import Memory

extension Memory.Lock {

    public static func lockAll(flags: Int32) throws(Error) {
        try check(mlockall(flags), Error.lockAll)
    }

    public static func unlockAll() throws(Error) {
        try check(munlockall(), Error.unlockAll)
    }
}
