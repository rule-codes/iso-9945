#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Socket.Address {

    public struct IPv4: Sendable, Equatable {
        internal var cValue: sockaddr_in

        public init(address: IETF.RFC.`791`.IPv4.Address = .any, port: IETF.RFC.`768`.Port = 0) {
            self.cValue = sockaddr_in()
            self.cValue.sin_family = sa_family_t(AF_INET)
            self.cValue.sin_port = port.bigEndian
            self.cValue.sin_addr.s_addr = address.bigEndian
            #if canImport(Darwin)

                self.cValue.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
            #endif
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.IPv4 {

    public var family: ISO.`9945`.Kernel.Socket.Address.Family {
        .inet
    }

    public var port: IETF.RFC.`768`.Port {
        get { IETF.RFC.`768`.Port(bigEndian: cValue.sin_port) }
        set { cValue.sin_port = newValue.bigEndian }
    }

    public var address: IETF.RFC.`791`.IPv4.Address {
        get { IETF.RFC.`791`.IPv4.Address(bigEndian: cValue.sin_addr.s_addr) }
        set { cValue.sin_addr.s_addr = newValue.bigEndian }
    }

    public static var size: ISO.`9945`.Kernel.Socket.Address.Length {
        ISO.`9945`.Kernel.Socket.Address.Length(UInt(MemoryLayout<sockaddr_in>.size))
    }
}

extension ISO.`9945`.Kernel.Socket.Address.IPv4 {

    public static func any(port: IETF.RFC.`768`.Port) -> Self {
        Self(address: .any, port: port)
    }

    public static func loopback(port: IETF.RFC.`768`.Port) -> Self {
        Self(address: .loopback, port: port)
    }
}

extension ISO.`9945`.Kernel.Socket.Address.IPv4 {

    public var storage: ISO.`9945`.Kernel.Socket.Address.Storage {
        var result = ISO.`9945`.Kernel.Socket.Address.Storage()
        withUnsafePointer(to: cValue) { src in
            withUnsafeMutablePointer(to: &result.cValue) { dst in
                unsafe UnsafeMutableRawPointer(dst)
                    .copyMemory(from: src, byteCount: MemoryLayout<sockaddr_in>.size)
            }
        }
        return result
    }
}

extension ISO.`9945`.Kernel.Socket.Address.IPv4 {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.cValue.sin_port == rhs.cValue.sin_port
            && lhs.cValue.sin_addr.s_addr == rhs.cValue.sin_addr.s_addr
    }
}
