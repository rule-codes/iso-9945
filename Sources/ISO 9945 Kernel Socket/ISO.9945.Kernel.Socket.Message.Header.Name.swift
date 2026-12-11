#if Socket
    extension ISO.`9945`.Kernel.Socket.Message.Header {

        @safe
        public struct Name {

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public var pointer: UnsafeMutableRawPointer?

            public var length: ISO.`9945`.Kernel.Socket.Address.Length

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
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
