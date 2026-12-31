internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread {

    @safe
    // SAFETY: the only stored field is a pthread_cond_t, which POSIX defines for use by several threads; it is read and written only through pthread_cond_* calls, which synchronize, and only after init.
    public final class Condition: @unchecked Sendable {
        // SAFETY: this type is the primitive itself, the binding of POSIX's pthread_cond_t, on which a thread parks until another signals it; an actor or an atomic cannot park a thread.
        private var cond: pthread_cond_t

        public init() {
            self.cond = pthread_cond_t()
            var attr = pthread_condattr_t()
            unsafe pthread_condattr_init(&attr)
            #if !os(macOS) && !os(iOS) && !os(tvOS) && !os(watchOS) && !os(visionOS)
                unsafe pthread_condattr_setclock(&attr, CLOCK_MONOTONIC)
            #endif
            unsafe pthread_cond_init(&self.cond, &attr)
            unsafe pthread_condattr_destroy(&attr)
        }

        deinit {
            unsafe pthread_cond_destroy(&cond)
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Condition {

    public func wait(mutex: borrowing ISO.`9945`.Kernel.Thread.Mutex.Inline) {
        _ = unsafe pthread_cond_wait(&cond, mutex.pointer)
    }

    public func wait(mutex: borrowing ISO.`9945`.Kernel.Thread.Mutex.Inline, timeout: Swift.Duration) -> Bool {
        var deadline = timespec()
        #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
            unsafe clock_gettime(CLOCK_REALTIME, &deadline)
        #else
            unsafe clock_gettime(CLOCK_MONOTONIC, &deadline)
        #endif
        deadline.advance(by: timespec(timeout))
        let result = unsafe pthread_cond_timedwait(&cond, mutex.pointer, &deadline)
        return result == 0
    }

    public func wait(mutex: borrowing ISO.`9945`.Kernel.Thread.Mutex.Inline.Checked) {
        wait(mutex: mutex.mutex)
    }

    public func wait(mutex: borrowing ISO.`9945`.Kernel.Thread.Mutex.Inline.Checked, timeout: Swift.Duration) -> Bool {
        wait(mutex: mutex.mutex, timeout: timeout)
    }

    public func wait(mutex: ISO.`9945`.Kernel.Thread.Mutex) {
        wait(mutex: mutex.storage)
    }

    public func wait(mutex: ISO.`9945`.Kernel.Thread.Mutex, timeout: Swift.Duration) -> Bool {
        wait(mutex: mutex.storage, timeout: timeout)
    }

    public func wait(mutex: ISO.`9945`.Kernel.Thread.Mutex.Checked) {
        wait(mutex: mutex.mutex)
    }

    public func wait(mutex: ISO.`9945`.Kernel.Thread.Mutex.Checked, timeout: Swift.Duration) -> Bool {
        wait(mutex: mutex.mutex, timeout: timeout)
    }
}

extension ISO.`9945`.Kernel.Thread.Condition {

    public func signal() {
        unsafe pthread_cond_signal(&cond)
    }

    public func broadcast() {
        unsafe pthread_cond_broadcast(&cond)
    }
}
