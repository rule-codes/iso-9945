internal import Error
import Memory

extension Memory.Lock {

    public static func lockAll(_ flags: All.Options) throws(Error) {
        try lockAll(flags: Int32(flags))
    }

    internal static func check(_ result: Int32, _ failure: (Error::Error.Code) -> Memory.Lock.Error) throws(Error) {
        guard result == 0 else {
            throw failure(.captureErrno())
        }
    }
}
