#if Terminal
    extension ISO.`9945`.Kernel.Termios.Attributes {

        public struct Action: Sendable, Hashable {
            @usableFromInline
            internal let _rawValue: Int32

            @_spi(Syscall)
            @inlinable
            public init(_rawValue: Int32) {
                self._rawValue = _rawValue
            }
        }
    }

    extension ISO.`9945`.Kernel.Termios.Attributes.Action {
        @_spi(Syscall)
        @inlinable
        public var rawValue: Int32 { _rawValue }
    }

    extension Int32 {

        /// The C value `action` stands for.
        init(_ action: ISO.`9945`.Kernel.Termios.Attributes.Action) {
            self = action._rawValue
        }
    }
#endif
