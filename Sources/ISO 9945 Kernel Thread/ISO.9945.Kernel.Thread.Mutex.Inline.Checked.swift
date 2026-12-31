internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread.Mutex.Inline {

    public struct Checked: ~Copyable, Sendable {
        // SAFETY: not a second lock: this is a mutex whose type is PTHREAD_MUTEX_ERRORCHECK, so POSIX reports a second lock by its owner and an unlock by any other thread.
        let mutex: ISO.`9945`.Kernel.Thread.Mutex.Inline

        public init() {
            self.mutex = ISO.`9945`.Kernel.Thread.Mutex.Inline(checked: ())
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex.Inline.Checked {

    public borrowing func lock() throws(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error) {
        let result = mutex.acquire()
        guard result == 0 else { throw .platform(.posix(result)) }
    }

    public borrowing func unlock() throws(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error) {
        let result = mutex.release()
        guard result == 0 else { throw .platform(.posix(result)) }
    }
}
