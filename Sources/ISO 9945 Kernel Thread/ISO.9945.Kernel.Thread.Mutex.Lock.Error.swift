internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread.Mutex.Lock {

    public enum Error: Swift::Error, Sendable {

        case contention

        case platform(Error::Error.Code)
    }
}
