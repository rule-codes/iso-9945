#if Environment

    public import String

    extension ISO.`9945`.Kernel.Environment {

        public struct Entry: ~Copyable, ~Escapable {

            @usableFromInline
            internal let _name: Swift::Span<String.Char>

            @usableFromInline
            internal let _value: Swift::Span<String.Char>

            @_lifetime(copy name, copy value)
            internal init(name: Swift::Span<String.Char>, value: Swift::Span<String.Char>) {
                self._name = name
                self._value = value
            }
        }
    }

    extension ISO.`9945`.Kernel.Environment.Entry {

        @inlinable
        public var name: Swift::Span<String.Char> {
            @_lifetime(copy self) borrowing get {
                _name
            }
        }

        @inlinable
        public var value: Swift::Span<String.Char> {
            @_lifetime(copy self) borrowing get {
                _value
            }
        }
    }

    extension ISO.`9945`.Kernel.Environment.Entry {

        @inlinable
        public var nameLength: Int {
            _name.count
        }

        @inlinable
        public var valueLength: Int {
            _value.count
        }
    }

    extension ISO.`9945`.Kernel.Environment.Entry: Swift.Sendable {}
#endif
