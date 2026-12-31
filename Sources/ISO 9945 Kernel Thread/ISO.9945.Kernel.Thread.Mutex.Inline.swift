internal import Builtin
internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread.Mutex {

    @safe
    @_rawLayout(like: pthread_mutex_t)
    // SAFETY: the storage is one pthread_mutex_t, which POSIX defines for use by several threads; it is read and written only through pthread_mutex_* calls, which synchronize, and only after init.
    public struct Inline: ~Copyable, @unchecked Sendable {
        // SAFETY: this type is the lock primitive itself, the binding of POSIX's pthread_mutex_t; a condition wait needs this mutex and no actor, atomic or Mutex can stand in for it.
        public init() {
            setUp(type: Int32(truncatingIfNeeded: PTHREAD_MUTEX_DEFAULT))
        }

        init(checked: Void) {
            setUp(type: Int32(truncatingIfNeeded: PTHREAD_MUTEX_ERRORCHECK))
        }

        deinit {
            unsafe pthread_mutex_destroy(pointer)
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex.Inline {

    public borrowing func lock() {
        let result = acquire()
        precondition(result == 0, "pthread_mutex_lock failed with code \(result)")
    }

    public borrowing func unlock() {
        let result = release()
        precondition(result == 0, "pthread_mutex_unlock failed with code \(result)")
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex.Inline {

    var pointer: UnsafeMutablePointer<pthread_mutex_t> {
        unsafe UnsafeMutablePointer<pthread_mutex_t>(Builtin.addressOfRawLayout(self))
    }

    private borrowing func setUp(type: Int32) {
        var attr = pthread_mutexattr_t()
        unsafe pthread_mutexattr_init(&attr)
        unsafe pthread_mutexattr_settype(&attr, type)
        let result = unsafe pthread_mutex_init(pointer, &attr)
        unsafe pthread_mutexattr_destroy(&attr)
        precondition(result == 0, "pthread_mutex_init failed with code \(result)")
    }

    borrowing func acquire() -> Int32 {
        unsafe pthread_mutex_lock(pointer)
    }

    borrowing func release() -> Int32 {
        unsafe pthread_mutex_unlock(pointer)
    }

    borrowing func tryAcquire() -> Int32 {
        unsafe pthread_mutex_trylock(pointer)
    }
}
