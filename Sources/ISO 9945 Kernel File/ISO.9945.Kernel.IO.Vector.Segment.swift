#if File
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.IO.Vector {

        @unsafe
        public struct Segment {

            @unsafe
            public var base: UnsafeMutableRawPointer?

            public var length: Cardinal

            @unsafe
            public init(base: UnsafeMutableRawPointer?, length: Cardinal) {
                unsafe self.base = unsafe base
                unsafe self.length = length
            }
        }
    }

    extension ISO.`9945`.Kernel.IO.Vector.Segment {

        @unsafe
        public init(_ buffer: UnsafeMutableRawBufferPointer) {
            unsafe self.base = buffer.baseAddress
            unsafe self.length = Cardinal(UInt(buffer.count))
        }

        @unsafe
        public init(_ buffer: UnsafeRawBufferPointer) {
            unsafe self.base = unsafe UnsafeMutableRawPointer(mutating: buffer.baseAddress)
            unsafe self.length = Cardinal(UInt(buffer.count))
        }
    }

    extension ISO.`9945`.Kernel.IO.Vector.Segment {

        var cValue: iovec {
            unsafe iovec(iov_base: unsafe base, iov_len: Int(bitPattern: length))
        }
    }
#endif
