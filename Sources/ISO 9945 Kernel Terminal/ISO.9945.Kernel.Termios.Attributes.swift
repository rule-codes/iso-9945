#if Terminal
    extension ISO.`9945`.Kernel.Termios {

        public struct Attributes: Sendable {

            @usableFromInline
            internal var _storage: Storage

            @usableFromInline
            internal init() {
                self._storage = Storage()
            }
        }
    }

    extension ISO.`9945`.Kernel.Termios.Attributes {

        @_spi(Syscall)
        @inlinable
        public init(_storage: Storage) {
            self._storage = _storage
        }

        @_spi(Syscall)
        @inlinable
        public var _rawStorage: Storage {
            get { _storage }
            set { _storage = newValue }
        }

        @_spi(Syscall)
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public mutating func withUnsafeMutableStorageBytes<T, E: Swift::Error>(
            _ body: (UnsafeMutableRawBufferPointer) throws(E) -> T
        ) throws(E) -> T {
            try withUnsafeMutableBytes(of: &_storage.bytes) {
                (buffer: UnsafeMutableRawBufferPointer) throws(E) -> T in
                try unsafe body(buffer)
            }
        }

        @_spi(Syscall)
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public func withUnsafeStorageBytes<T, E: Swift::Error>(
            _ body: (UnsafeRawBufferPointer) throws(E) -> T
        ) throws(E) -> T {
            try withUnsafeBytes(of: _storage.bytes) {
                (buffer: UnsafeRawBufferPointer) throws(E) -> T in
                try unsafe body(buffer)
            }
        }
    }
#endif
