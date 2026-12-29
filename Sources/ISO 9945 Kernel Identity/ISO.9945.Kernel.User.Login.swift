internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.User {

    public enum Login {}
}

extension ISO.`9945`.Kernel.User.Login {

    public static func name() throws(Error) -> String? {
        try unsafe name { buffer, count in
            unsafe getlogin_r(buffer, count)
        }
    }

    internal static func name(
        _ call: (UnsafeMutablePointer<CChar>, Int) -> Int32
    ) throws(Error) -> String? {
        do throws(Error::Error) {
            return try unsafe ISO.`9945`.Kernel.Reentrant.call(capacity: 256) { buffer, count in
                let code = unsafe call(buffer, count)
                return unsafe (code, code == 0 ? String(cString: buffer) : nil)
            }
        } catch {
            switch error.code {
            case .posix(ENXIO), .posix(ENOTTY), .posix(ENOENT):
                return nil

            default:
                throw .lookup(error.code)
            }
        }
    }
}
