internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread.Handle {

    public struct Identity: Sendable {

        public let bitPattern: UInt

        public init(bitPattern: UInt) {
            self.bitPattern = bitPattern
        }
    }
}

// On Darwin, glibc and Musl pthread_equal compares the two numbers, as the synthesized == does.
extension ISO.`9945`.Kernel.Thread.Handle.Identity: Equatable {}

extension ISO.`9945`.Kernel.Thread.Handle.Identity {

    public static var current: Self {
        #if canImport(Darwin) || canImport(Musl)
            unsafe Self(bitPattern: UInt(bitPattern: pthread_self()))
        #else
            Self(bitPattern: pthread_self())
        #endif
    }

    @unsafe
    public func join() throws(ISO.`9945`.Kernel.Thread.Error) {
        #if canImport(Darwin) || canImport(Musl)
            guard let thread = unsafe pthread_t(bitPattern: bitPattern) else { throw .join(.ESRCH) }
            let result = unsafe pthread_join(thread, nil)
        #else
            guard bitPattern != 0 else { throw .join(.ESRCH) }
            let result = pthread_join(bitPattern, nil)
        #endif
        guard result == 0 else {
            throw .join(.posix(result))
        }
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
