internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread {

    @safe
    // SAFETY: the only stored field is a pthread_mutex_t, which POSIX defines for use by several threads; it is read and written only through pthread_mutex_* calls, which synchronize, and only after init.
    public final class Mutex: @unchecked Sendable {
        // SAFETY: this type is the lock primitive itself, the binding of POSIX's pthread_mutex_t; a condition wait needs this mutex and no actor, atomic or Mutex can stand in for it.
        #if canImport(Darwin) || canImport(Musl)
            // swift-linter:disable:next legacy lock
            // REASON: this type is the binding of POSIX's pthread_mutex_t, which pthread_cond_wait needs; Lock<Value> and Mutex are built above it, not below.
            private var mutex = pthread_mutex_t()
        #else
            // swift-linter:disable:next legacy lock
            // REASON: this type is the binding of POSIX's pthread_mutex_t, which pthread_cond_wait needs; Lock<Value> and Mutex are built above it, not below.
            private var mutex = unsafe pthread_mutex_t()
        #endif

        public init() {
            setUp(type: Int32(truncatingIfNeeded: PTHREAD_MUTEX_DEFAULT))
        }

        init(checked: Void) {
            setUp(type: Int32(truncatingIfNeeded: PTHREAD_MUTEX_ERRORCHECK))
        }

        deinit {
            unsafe pthread_mutex_destroy(&mutex)
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex {

    public func unlock() {
        let result = release()
        precondition(result == 0, "pthread_mutex_unlock failed with code \(result)")
    }

    public var lock: Lock { Lock(mutex: self) }
}

extension ISO.`9945`.Kernel.Thread.Mutex {

    private func setUp(type: Int32) {
        var attr = pthread_mutexattr_t()
        unsafe pthread_mutexattr_init(&attr)
        unsafe pthread_mutexattr_settype(&attr, type)
        let result = unsafe pthread_mutex_init(&mutex, &attr)
        unsafe pthread_mutexattr_destroy(&attr)
        precondition(result == 0, "pthread_mutex_init failed with code \(result)")
    }

    func acquireBlocking() {
        let result = acquire()
        precondition(result == 0, "pthread_mutex_lock failed with code \(result)")
    }

    func acquire() -> Int32 {
        unsafe pthread_mutex_lock(&mutex)
    }

    func release() -> Int32 {
        unsafe pthread_mutex_unlock(&mutex)
    }

    func tryAcquire() -> Int32 {
        unsafe pthread_mutex_trylock(&mutex)
    }

    public func withLock<T, E: Swift::Error>(_ body: () throws(E) -> T) throws(E) -> T {
        lock()
        defer { unlock() }
        return try body()
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex {

    func withUnsafeMutablePointer<T>(_ body: (UnsafeMutablePointer<pthread_mutex_t>) -> T) -> T {
        #if canImport(Darwin) || canImport(Musl)
            Swift::withUnsafeMutablePointer(to: &mutex, body)
        #else
            unsafe Swift::withUnsafeMutablePointer(to: &mutex, body)
        #endif
    }
}
