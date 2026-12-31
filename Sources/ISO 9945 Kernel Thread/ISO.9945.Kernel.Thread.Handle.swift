internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread {

    @safe
    public struct Handle: ~Copyable {
        internal let rawValue: pthread_t

        internal init(rawValue: pthread_t) {
            #if canImport(Darwin) || canImport(Musl)
                unsafe self.rawValue = rawValue
            #else
                self.rawValue = rawValue
            #endif
        }
    }
}

#if canImport(Darwin) || canImport(Musl)
    // SAFETY: on Darwin and with musl pthread_t is a pointer, so plain Sendable does not compile; the only stored field is that pthread_t, a `let` set in init, and POSIX lets any thread join or detach a thread by its ID.
    extension ISO.`9945`.Kernel.Thread.Handle: @unchecked Sendable {}
#else
    extension ISO.`9945`.Kernel.Thread.Handle: Sendable {}
#endif

extension ISO.`9945`.Kernel.Thread.Handle {

    public consuming func join() throws(ISO.`9945`.Kernel.Thread.Error) {
        #if canImport(Darwin) || canImport(Musl)
            let result = unsafe pthread_join(rawValue, nil)
        #else
            let result = pthread_join(rawValue, nil)
        #endif
        guard result == 0 else {
            throw .join(.posix(result))
        }
    }

    public consuming func detach() throws(ISO.`9945`.Kernel.Thread.Error) {
        #if canImport(Darwin) || canImport(Musl)
            let result = unsafe pthread_detach(rawValue)
        #else
            let result = pthread_detach(rawValue)
        #endif
        guard result == 0 else {
            throw .detach(.posix(result))
        }
    }

    public var isCurrent: Bool {
        #if canImport(Darwin) || canImport(Musl)
            unsafe (pthread_equal(pthread_self(), rawValue) != 0)
        #else
            pthread_equal(pthread_self(), rawValue) != 0
        #endif
    }
}

extension ISO.`9945`.Kernel.Thread.Handle: Swift.Equatable {

    public static func == (lhs: borrowing Self, rhs: borrowing Self) -> Bool {
        #if canImport(Darwin) || canImport(Musl)
            unsafe pthread_equal(lhs.rawValue, rhs.rawValue) != 0
        #else
            pthread_equal(lhs.rawValue, rhs.rawValue) != 0
        #endif
    }
}

extension ISO.`9945`.Kernel.Thread.Handle: Swift.Hashable {

    public borrowing func hash(into hasher: inout Hasher) {
        #if canImport(Darwin) || canImport(Musl)
            unsafe hasher.combine(UInt(bitPattern: rawValue))
        #else
            hasher.combine(rawValue)
        #endif
    }
}
