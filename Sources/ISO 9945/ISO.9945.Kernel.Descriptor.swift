internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel {

    public struct Descriptor: ~Copyable, Sendable {
        @usableFromInline
        package var _raw: Int32

        @usableFromInline
        package init(_raw: Int32) {
            self._raw = _raw
        }

        deinit {
            #if !os(Windows)
                guard isValid else { return }
                _ = ISO_9945_C_Library::close(_raw)
            #endif
        }
    }
}

extension ISO.`9945`.Kernel.Descriptor {

    public static var invalid: Self {
        Self(_raw: -1)
    }

    @inlinable
    public var isValid: Bool {
        _raw >= 0
    }
}

extension ISO.`9945`.Kernel.Descriptor {

    @_spi(Syscall)
    @inlinable
    public init(_rawValue: Int32) {
        self._raw = _rawValue
    }

    @_spi(Syscall)
    @inlinable
    public var _rawValue: Int32 { _raw }
}

extension ISO.`9945`.Kernel.Descriptor {

    @_spi(Syscall)
    @inlinable
    public consuming func take() -> Int32 {
        let raw = _raw
        _raw = -1
        return raw
    }
}
