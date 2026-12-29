internal import ISO_9945_C_Library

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

    @unsafe
    public func withUnsafeBytes<R, E: Swift::Error>(
        _ body: (UnsafeRawPointer, UInt32) throws(E) -> R
    ) throws(E) -> R {
        try Swift::withUnsafePointer(to: cValue) { (pointer: UnsafePointer<sockaddr_storage>) throws(E) -> R in
            try unsafe body(UnsafeRawPointer(pointer), UInt32(clamping: MemoryLayout<sockaddr_storage>.size))
        }
    }

    @unsafe
    public mutating func withUnsafeMutableBytes<R, E: Swift::Error>(
        _ body: (UnsafeMutableRawPointer, UInt32) throws(E) -> R
    ) throws(E) -> R {
        try Swift::withUnsafeMutablePointer(to: &cValue) {
            (pointer: UnsafeMutablePointer<sockaddr_storage>) throws(E) -> R in
            try unsafe body(UnsafeMutableRawPointer(pointer), UInt32(clamping: MemoryLayout<sockaddr_storage>.size))
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Storage {

    public var ipv4: ISO.`9945`.Kernel.Socket.Address.IPv4? {
        guard family == .inet else { return nil }
        var result = ISO.`9945`.Kernel.Socket.Address.IPv4()
        copy(into: &result.cValue)
        return result
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Storage {

    public var ipv6: ISO.`9945`.Kernel.Socket.Address.IPv6? {
        guard family == .inet6 else { return nil }
        var result = ISO.`9945`.Kernel.Socket.Address.IPv6()
        copy(into: &result.cValue)
        return result
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Storage {

    public var unix: ISO.`9945`.Kernel.Socket.Address.Unix? {
        guard family == .unix else { return nil }
        var result = ISO.`9945`.Kernel.Socket.Address.Unix()
        copy(into: &result.cValue)
        return result
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Storage {

    internal init<Address>(copying address: Address) {
        self.init()
        withUnsafePointer(to: address) { source in
            withUnsafeMutablePointer(to: &cValue) { destination in
                unsafe UnsafeMutableRawPointer(destination)
                    .copyMemory(from: source, byteCount: Self.count(of: Address.self))
            }
        }
    }

    private func copy<Address>(into address: inout Address) {
        withUnsafePointer(to: cValue) { source in
            withUnsafeMutablePointer(to: &address) { destination in
                unsafe UnsafeMutableRawPointer(destination)
                    .copyMemory(from: source, byteCount: Self.count(of: Address.self))
            }
        }
    }

    private static func count<Address>(of address: Address.Type) -> Int {
        min(MemoryLayout<Address>.size, MemoryLayout<sockaddr_storage>.size)
    }
}
