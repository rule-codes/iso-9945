internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.User {

    public enum Login {}
}

extension ISO.`9945`.Kernel.User.Login {

    private static let maximumBufferSize = 1 << 16

    public static func name() throws(Error) -> String? {
        var bufferSize = initialBufferSize()
        while true {
            var buffer = [CChar](repeating: 0, count: bufferSize)
            let (rc, name) = buffer.withUnsafeMutableBufferPointer { bufferPtr -> (Int32, String?) in
                guard let base = bufferPtr.baseAddress else {
                    preconditionFailure("login buffer is non-empty")
                }
                let rc = unsafe getlogin_r(base, numericCast(bufferPtr.count))
                return unsafe (rc, rc == 0 ? String(cString: base) : nil)
            }

            if rc == 0 {
                return name
            }

            if rc == ERANGE, bufferSize < maximumBufferSize {
                bufferSize *= 2
                continue
            }

            if rc == ENXIO {
                return nil
            }

            throw .lookup(.posix(rc))
        }
    }

    private static func initialBufferSize() -> Int {
        256
    }
}
