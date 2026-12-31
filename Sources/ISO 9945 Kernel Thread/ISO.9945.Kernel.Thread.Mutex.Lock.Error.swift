internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread.Mutex.Lock {

    public enum Error: Swift::Error {

        case contention

        case platform(Error::Error.Code)
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex.Lock.Error: Swift.Equatable {}
extension ISO.`9945`.Kernel.Thread.Mutex.Lock.Error: Swift.Hashable {}
