internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread.Mutex {

    public struct Checked: Sendable {
        // SAFETY: not a second lock: this is a mutex whose type is PTHREAD_MUTEX_ERRORCHECK, so POSIX reports a second lock by its owner and an unlock by any other thread.
        let mutex: ISO.`9945`.Kernel.Thread.Mutex

        public init() {
            self.mutex = ISO.`9945`.Kernel.Thread.Mutex(checked: ())
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex.Checked {

    public func lock() throws(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error) {
        let result = mutex.storage.acquire()
        guard result == 0 else { throw .platform(.posix(result)) }
    }

    public func unlock() throws(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error) {
        let result = mutex.storage.release()
        guard result == 0 else { throw .platform(.posix(result)) }
    }
}
