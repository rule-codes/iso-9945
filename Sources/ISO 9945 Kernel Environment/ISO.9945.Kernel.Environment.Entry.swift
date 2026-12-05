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
        public init(
            base: UnsafePointer<String.Char>,
            separator: Cardinal,
            length: Cardinal
        ) {
            unsafe (self._base = base)
            self._separator = Int(bitPattern: separator)
            self._length = Int(bitPattern: length)
        }
    }
}

extension ISO.`9945`.Kernel.Environment.Entry {

    @_spi(Syscall)
    @inlinable
    @_lifetime(borrow base)
    @unsafe
    @available(*, deprecated, message: "rewrite: Entry(base: $0, separator: Cardinal(UInt($1)), length: Cardinal(UInt($2)))")
    public init(
        base: UnsafePointer<String.Char>,
        separator: Int,
        length: Int
    ) {
        unsafe self.init(base: base, separator: Cardinal(UInt(separator)), length: Cardinal(UInt(length)))
    }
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
