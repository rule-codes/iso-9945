internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread {

    public final class Key: Sendable {
        private let key: pthread_key_t

        public init() throws(ISO.`9945`.Kernel.Thread.Error) {
            var created = pthread_key_t()

            let result = unsafe pthread_key_create(&created, nil)
            guard result == 0 else {
                throw .keyCreate(.posix(result))
            }
            self.key = created
        }

        @unsafe
        public init(
            destructor: @convention(c) (UnsafeMutableRawPointer) -> Void
        ) throws(ISO.`9945`.Kernel.Thread.Error) {
            var created = pthread_key_t()

            let result: Int32
            #if canImport(Darwin)
                result = unsafe pthread_key_create(&created, destructor)
            #else

                let optDestructor = unsafe unsafeBitCast(
                    destructor,
                    to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self
                )
                result = unsafe pthread_key_create(&created, optDestructor)
            #endif
            guard result == 0 else {
                throw .keyCreate(.posix(result))
            }
            self.key = created
        }

        deinit {
            pthread_key_delete(key)
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Key {

    @unsafe
    public var value: UnsafeMutableRawPointer? {
        get {
            unsafe pthread_getspecific(key)
        }
        set {
            unsafe _ = pthread_setspecific(key, newValue)
        }
    }

    @unsafe
    public func setValue(_ newValue: UnsafeMutableRawPointer?) throws(ISO.`9945`.Kernel.Thread.Error) {

        let result = unsafe pthread_setspecific(key, newValue)
        guard result == 0 else {
            throw .keySet(.posix(result))
        }
    }
}
