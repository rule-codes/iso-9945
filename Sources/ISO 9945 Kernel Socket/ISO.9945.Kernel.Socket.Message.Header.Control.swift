#if Socket
    extension ISO.`9945`.Kernel.Socket.Message.Header {

        @safe
        public struct Control {

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public var pointer: UnsafeMutableRawBufferPointer?

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public init(pointer: UnsafeMutableRawBufferPointer? = nil) {
                unsafe self.pointer = pointer
            }
        }
    }
#endif
