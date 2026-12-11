#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Socket.Address {

    public struct Storage: Sendable {
        internal var cValue: sockaddr_storage

        public init() {
            self.cValue = sockaddr_storage()
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Storage {

    public var family: ISO.`9945`.Kernel.Socket.Address.Family {
        ISO.`9945`.Kernel.Socket.Address.Family(rawValue: Int32(cValue.ss_family))
    }

    public static var size: ISO.`9945`.Kernel.Socket.Address.Length {
        ISO.`9945`.Kernel.Socket.Address.Length(UInt(MemoryLayout<sockaddr_storage>.size))
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Storage {

    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public func withUnsafeBytes<R, E: Swift::Error>(
        _ body: (UnsafeRawPointer, UInt32) throws(E) -> R
    ) throws(E) -> R {
        try Swift::withUnsafeBytes(of: cValue) {
            (buffer: UnsafeRawBufferPointer) throws(E) -> R in
            guard let base = buffer.baseAddress else {
                preconditionFailure("A sockaddr_storage buffer is non-empty")
            }
            return try unsafe body(base, UInt32(buffer.count))
        }
    }

    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public mutating func withUnsafeMutableBytes<R, E: Swift::Error>(
        _ body: (UnsafeMutableRawPointer, UInt32) throws(E) -> R
    ) throws(E) -> R {
        try Swift::withUnsafeMutableBytes(of: &cValue) {
            (buffer: UnsafeMutableRawBufferPointer) throws(E) -> R in
            guard let base = buffer.baseAddress else {
                preconditionFailure("A sockaddr_storage buffer is non-empty")
            }
            return try unsafe body(base, UInt32(buffer.count))
        }
    }
}
