#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Thread {

    @safe
    // swift-linter:disable:next unchecked sendable without reason
    // REASON: the only stored field is a pthread_cond_t, which POSIX defines for use by several threads; it is read and written only through pthread_cond_* calls, which synchronize, and only after init.
    public final class Condition: @unchecked Sendable {
        // swift-linter:disable:next lock without reason
        // REASON: this type is the primitive itself, the binding of POSIX's pthread_cond_t, on which a thread parks until another signals it; an actor or an atomic cannot park a thread.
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

    public func wait(mutex: ISO.`9945`.Kernel.Thread.Mutex) {
        _ = unsafe mutex.withUnsafeMutablePointer { mutexPtr in
            unsafe pthread_cond_wait(&cond, mutexPtr)
        }
    }

    public func wait(mutex: ISO.`9945`.Kernel.Thread.Mutex, timeout: Swift.Duration) -> Bool {
        unsafe mutex.withUnsafeMutablePointer { mutexPtr in
            let (seconds, attoseconds) = timeout.components
            var ts = timespec()
            #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
                ts.tv_sec = Int(seconds)
                ts.tv_nsec = Int(attoseconds / 1_000_000_000)
                let result = unsafe pthread_cond_timedwait_relative_np(&cond, mutexPtr, &ts)
            #else
                unsafe clock_gettime(CLOCK_MONOTONIC, &ts)
                ts.tv_sec += Int(seconds)
                ts.tv_nsec += Int(attoseconds / 1_000_000_000)
                if ts.tv_nsec >= 1_000_000_000 {
                    ts.tv_sec += 1
                    ts.tv_nsec -= 1_000_000_000
                }
                let result = unsafe pthread_cond_timedwait(&cond, mutexPtr, &ts)
            #endif
            return result == 0
        }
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
