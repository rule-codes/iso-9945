#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Thread {

    // swift-linter:disable:next unchecked sendable without reason
    // REASON: the only stored field is a pthread_key_t, set once in init and not changed after; pthread_getspecific and pthread_setspecific are thread-safe and act on the calling thread's own value.
    public final class Key: @unchecked Sendable {
        private var key: pthread_key_t

        public init() throws(ISO.`9945`.Kernel.Thread.Error) {
            self.key = pthread_key_t()

            let result = unsafe pthread_key_create(&self.key, nil)
            guard result == 0 else {
                throw .keyCreate(.posix(result))
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public init(
            destructor: @convention(c) (UnsafeMutableRawPointer) -> Void
        ) throws(ISO.`9945`.Kernel.Thread.Error) {
            self.key = pthread_key_t()

            let result: Int32
            #if canImport(Darwin)
                result = unsafe pthread_key_create(&self.key, destructor)
            #else

                let optDestructor = unsafe unsafeBitCast(
                    destructor,
                    to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self
                )
                result = unsafe pthread_key_create(&self.key, optDestructor)
            #endif
            guard result == 0 else {
                throw .keyCreate(.posix(result))
            }
        }

        deinit {
            pthread_key_delete(key)
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Key {

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public var value: UnsafeMutableRawPointer? {
        get {
            unsafe pthread_getspecific(key)
        }
        set {
            unsafe _ = pthread_setspecific(key, newValue)
        }
    }

    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public func setValue(_ newValue: UnsafeMutableRawPointer?) throws(ISO.`9945`.Kernel.Thread.Error) {

        let result = unsafe pthread_setspecific(key, newValue)
        guard result == 0 else {
            throw .keySet(.posix(result))
        }
    }
}
