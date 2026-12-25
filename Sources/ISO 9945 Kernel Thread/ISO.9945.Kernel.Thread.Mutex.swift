internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread {

    @safe
    // SAFETY: the only stored field is a pthread_mutex_t, which POSIX defines for use by several threads; it is read and written only through pthread_mutex_* calls, which synchronize, and only after init.
    public final class Mutex: @unchecked Sendable {
        // SAFETY: this type is the lock primitive itself, the binding of POSIX's pthread_mutex_t; a condition wait needs this mutex and no actor, atomic or Mutex can stand in for it.
        // swift-linter:disable:next legacy lock
        // REASON: this type is the binding of POSIX's pthread_mutex_t, which pthread_cond_wait needs; Lock<Value> and Mutex are built above it, not below.
        private var mutex: pthread_mutex_t

        public init(kind: Kind = .default) {
            #if canImport(Darwin) || canImport(Musl)
                // swift-linter:disable:next legacy lock
                // REASON: this type is the binding of POSIX's pthread_mutex_t, which pthread_cond_wait needs; Lock<Value> and Mutex are built above it, not below.
                self.mutex = pthread_mutex_t()
            #else
                // swift-linter:disable:next legacy lock
                // REASON: this type is the binding of POSIX's pthread_mutex_t, which pthread_cond_wait needs; Lock<Value> and Mutex are built above it, not below.
                unsafe self.mutex = pthread_mutex_t()
            #endif
            var attr = pthread_mutexattr_t()
            unsafe pthread_mutexattr_init(&attr)
            switch kind {
            case .default:
                break

            case .errorChecking:
                let typed = unsafe pthread_mutexattr_settype(&attr, Int32(PTHREAD_MUTEX_ERRORCHECK))
                precondition(typed == 0, "pthread_mutexattr_settype failed with code \(typed)")
            }
            let result = unsafe pthread_mutex_init(&self.mutex, &attr)
            unsafe pthread_mutexattr_destroy(&attr)
            precondition(result == 0, "pthread_mutex_init failed with code \(result)")
        }

        deinit {
            unsafe pthread_mutex_destroy(&mutex)
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex {

    public func unlock() {
        let result = unsafe pthread_mutex_unlock(&mutex)
        precondition(result == 0, "pthread_mutex_unlock failed with code \(result)")
    }

    public var lock: Lock { Lock(mutex: self) }
}

extension ISO.`9945`.Kernel.Thread.Mutex {

    func acquireBlocking() {
        let result = unsafe pthread_mutex_lock(&mutex)
        precondition(result == 0, "pthread_mutex_lock failed with code \(result)")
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
