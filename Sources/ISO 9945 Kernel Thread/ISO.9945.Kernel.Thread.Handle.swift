#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Thread {

    @safe
    // swift-linter:disable:next unchecked sendable noncopyable
    // REASON: pthread_t is an integer on Linux but a pointer on Darwin, where plain Sendable does not compile.
    // swift-linter:disable:next unchecked sendable without reason
    // REASON: the only stored field is a pthread_t, a `let` set in init; POSIX lets any thread join or detach a thread by its ID.
    public struct Handle: ~Copyable, @unchecked Sendable {
        internal let rawValue: pthread_t

        internal init(rawValue: pthread_t) {
            #if canImport(Darwin)
                unsafe (self.rawValue = rawValue)
            #else
                self.rawValue = rawValue
            #endif
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Handle {

    public consuming func join() throws(ISO.`9945`.Kernel.Thread.Error) {
        #if canImport(Darwin)
            let result = unsafe pthread_join(rawValue, nil)
        #else
            let result = pthread_join(rawValue, nil)
        #endif
        guard result == 0 else {
            throw .join(.posix(result))
        }
    }

    public consuming func detach() throws(ISO.`9945`.Kernel.Thread.Error) {
        #if canImport(Darwin)
            let result = unsafe pthread_detach(rawValue)
        #else
            let result = pthread_detach(rawValue)
        #endif
        guard result == 0 else {
            throw .detach(.posix(result))
        }
    }

    public var isCurrent: Bool {
        #if canImport(Darwin)
            unsafe (pthread_equal(pthread_self(), rawValue) != 0)
        #else
            pthread_equal(pthread_self(), rawValue) != 0
        #endif
    }
}
