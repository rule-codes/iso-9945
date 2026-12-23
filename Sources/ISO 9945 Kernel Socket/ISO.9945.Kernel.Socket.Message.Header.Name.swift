#if Socket
    extension ISO.`9945`.Kernel.Socket.Message.Header {

        @safe
        public struct Name {

            @unsafe
            public var pointer: UnsafeMutableRawPointer?

            public var length: ISO.`9945`.Kernel.Socket.Address.Length

            @unsafe
            public init(
                pointer: UnsafeMutableRawPointer? = nil,
                length: ISO.`9945`.Kernel.Socket.Address.Length = ISO.`9945`.Kernel.Socket.Address.Length(
                    UInt(0)
                )
            ) {
                unsafe self.pointer = pointer
                self.length = length
            }
        }
    }
#endif
