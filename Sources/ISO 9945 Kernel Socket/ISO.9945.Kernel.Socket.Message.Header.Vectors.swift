#if Socket
    public import ISO_9945_Kernel_File

    extension ISO.`9945`.Kernel.Socket.Message.Header {

        @safe
        public struct Vectors {

            @unsafe
            public var pointer: UnsafeMutablePointer<ISO.`9945`.Kernel.IO.Vector.Segment>?

            public var count: Cardinal

            @unsafe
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
