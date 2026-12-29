internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread.Handle {

    public struct Identity: Sendable {

        public let bitPattern: UInt

        public init(bitPattern: UInt) {
            self.bitPattern = bitPattern
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Handle.Identity: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        #if canImport(Darwin) || canImport(Musl)
            unsafe (pthread_equal(lhs.thread, rhs.thread) != 0)
        #else
            pthread_equal(lhs.thread, rhs.thread) != 0
        #endif
    }
}

extension ISO.`9945`.Kernel.Thread.Handle.Identity {

    public static var current: Self {
        #if canImport(Darwin) || canImport(Musl)
            unsafe Self(bitPattern: UInt(bitPattern: pthread_self()))
        #else
            Self(bitPattern: pthread_self())
        #endif
    }

    public func join() throws(ISO.`9945`.Kernel.Thread.Error) {
        #if canImport(Darwin) || canImport(Musl)
            let result = unsafe pthread_join(thread, nil)
        #else
            let result = pthread_join(thread, nil)
        #endif
        guard result == 0 else {
            throw .join(.posix(result))
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Handle.Identity {

    internal var thread: pthread_t {
        #if canImport(Darwin) || canImport(Musl)
            guard let thread = unsafe pthread_t(bitPattern: bitPattern) else {
                preconditionFailure("no thread has the identity zero")
            }
            return unsafe thread
        #else
            bitPattern
        #endif
    }
}

extension ISO.`9945`.Kernel.Thread.Handle {

    public consuming func relinquish() -> Identity {
        #if canImport(Darwin) || canImport(Musl)
            unsafe Identity(bitPattern: UInt(bitPattern: rawValue))
        #else
            Identity(bitPattern: rawValue)
        #endif
    }
}
