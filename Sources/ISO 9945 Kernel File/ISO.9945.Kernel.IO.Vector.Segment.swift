#if File
    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.IO.Vector {

        @unsafe
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: a segment is C's struct iovec, an address and a length of memory its caller owns; the type is @unsafe, and the caller keeps that memory alive and unshared for the readv, writev, sendmsg or recvmsg call that reads it.
        public struct Segment: @unchecked Sendable {

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public var base: UnsafeMutableRawPointer?

            public var length: Cardinal

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
            public init(base: UnsafeMutableRawPointer?, length: Cardinal) {
                unsafe self.base = unsafe base
                unsafe self.length = length
            }
        }
    }

    extension ISO.`9945`.Kernel.IO.Vector.Segment {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public init(_ buffer: UnsafeMutableRawBufferPointer) {
            unsafe self.base = buffer.baseAddress
            unsafe self.length = Cardinal(UInt(buffer.count))
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public init(_ buffer: UnsafeRawBufferPointer) {
            unsafe self.base = unsafe UnsafeMutableRawPointer(mutating: buffer.baseAddress)
            unsafe self.length = Cardinal(UInt(buffer.count))
        }
    }

    extension ISO.`9945`.Kernel.IO.Vector.Segment {

        var cValue: iovec {
            unsafe iovec(iov_base: unsafe base, iov_len: Int(bitPattern: length))
        }

        @unsafe
        init(_ cValue: iovec) {
            unsafe self.base = unsafe cValue.iov_base
            unsafe self.length = unsafe Cardinal(UInt(cValue.iov_len))
        }
    }
#endif
