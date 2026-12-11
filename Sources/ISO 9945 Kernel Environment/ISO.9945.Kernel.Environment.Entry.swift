#if Environment
    public import String

    extension ISO.`9945`.Kernel.Environment {

        @safe public struct Entry: ~Copyable, ~Escapable {

            @usableFromInline
            internal let _base: UnsafePointer<String.Char>

            @usableFromInline
            internal let _separator: Int

            @usableFromInline
            internal let _length: Int

            @_spi(Syscall)
            @inlinable
            @_lifetime(borrow base)
            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public init(
                base: UnsafePointer<String.Char>,
                separator: Cardinal,
                length: Cardinal
            ) {
                unsafe self._base = base
                self._separator = Int(bitPattern: separator)
                self._length = Int(bitPattern: length)
            }
        }
    }

    extension ISO.`9945`.Kernel.Environment.Entry {
    }

    extension ISO.`9945`.Kernel.Environment.Entry {

        @inlinable
        public var name: Swift::Span<String.Char> {
            @_lifetime(copy self) borrowing get {
                let s = unsafe Span(_unsafeStart: _base, count: _separator)
                return unsafe _overrideLifetime(s, copying: self)
            }
        }

        @inlinable
        public var value: Swift::Span<String.Char> {
            @_lifetime(copy self) borrowing get {
                let s = unsafe Span(
                    _unsafeStart: _base + _separator + 1,
                    count: _length - _separator - 1
                )
                return unsafe _overrideLifetime(s, copying: self)
            }
        }
    }

    extension ISO.`9945`.Kernel.Environment.Entry {

        @inlinable
        public var nameLength: Int {
            _separator
        }

        @inlinable
        public var valueLength: Int {
            _length - _separator - 1
        }
    }
#endif
