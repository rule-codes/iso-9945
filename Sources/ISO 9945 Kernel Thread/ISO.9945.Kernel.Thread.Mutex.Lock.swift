#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Thread.Mutex {

    public struct Lock: Sendable {
        // swift-linter:disable:next lock without reason
        // REASON: not a second lock: this is a view of the mutex it was made from, the lock primitive itself, and holds only that reference to name the ways to take it.
        let mutex: ISO.`9945`.Kernel.Thread.Mutex
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex.Lock {

    public func callAsFunction() {
        mutex.acquireBlocking()
    }

    public func immediate() throws(Error) {
        let result = mutex.tryAcquire()
        guard result != 0 else { return }
        guard result == EBUSY else {
            throw .platform(.posix(result))
        }
        throw .contention
    }
}
