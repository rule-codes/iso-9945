#if Socket
    public import ISO_9945_Kernel_File

    extension ISO.`9945`.Kernel.Socket.Message.Header {

        @safe
        public struct Vectors {

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public var pointer: UnsafeMutablePointer<ISO.`9945`.Kernel.IO.Vector.Segment>?

            public var count: Cardinal

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public init(
                pointer: UnsafeMutablePointer<ISO.`9945`.Kernel.IO.Vector.Segment>? = nil,
                count: Cardinal = 0
            ) {
                unsafe self.pointer = pointer
                self.count = count
            }
        }
    }
#endif
