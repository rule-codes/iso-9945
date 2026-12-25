internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Socket.Address {

    public struct IPv6: Sendable {
        internal var cValue: sockaddr_in6

        public init(port: IETF.RFC.`768`.Port = 0) {
            self.cValue = sockaddr_in6()
            self.cValue.sin6_family = sa_family_t(AF_INET6)
            self.cValue.sin6_port = port.bigEndian
        }

        public init(
            address: (
                UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8
            ),
            port: IETF.RFC.`768`.Port = 0,
            flowInfo: UInt32 = 0,
            scopeId: UInt32 = 0
        ) {
            self.cValue = sockaddr_in6()
            self.cValue.sin6_family = sa_family_t(AF_INET6)
            self.cValue.sin6_port = port.bigEndian
            self.cValue.sin6_flowinfo = flowInfo
            self.cValue.sin6_scope_id = scopeId

            withUnsafeMutableBytes(of: &self.cValue.sin6_addr) { dst in
                withUnsafeBytes(of: address) { src in
                    unsafe dst.copyMemory(from: src)
                }
            }
        }

        public init(
            segments: (
                UInt16, UInt16, UInt16, UInt16,
                UInt16, UInt16, UInt16, UInt16
            ),
            port: IETF.RFC.`768`.Port = 0,
            flowInfo: UInt32 = 0,
            scopeId: UInt32 = 0
        ) {
            self.init(
                address: (
                    UInt8(truncatingIfNeeded: segments.0 >> 8),
                    UInt8(truncatingIfNeeded: segments.0),
                    UInt8(truncatingIfNeeded: segments.1 >> 8),
                    UInt8(truncatingIfNeeded: segments.1),
                    UInt8(truncatingIfNeeded: segments.2 >> 8),
                    UInt8(truncatingIfNeeded: segments.2),
                    UInt8(truncatingIfNeeded: segments.3 >> 8),
                    UInt8(truncatingIfNeeded: segments.3),
                    UInt8(truncatingIfNeeded: segments.4 >> 8),
                    UInt8(truncatingIfNeeded: segments.4),
                    UInt8(truncatingIfNeeded: segments.5 >> 8),
                    UInt8(truncatingIfNeeded: segments.5),
                    UInt8(truncatingIfNeeded: segments.6 >> 8),
                    UInt8(truncatingIfNeeded: segments.6),
                    UInt8(truncatingIfNeeded: segments.7 >> 8),
                    UInt8(truncatingIfNeeded: segments.7)
                ),
                port: port,
                flowInfo: flowInfo,
                scopeId: scopeId
            )
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.IPv6 {

    public var family: ISO.`9945`.Kernel.Socket.Address.Family {
        .inet6
    }

    public var port: IETF.RFC.`768`.Port {
        get { IETF.RFC.`768`.Port(bigEndian: cValue.sin6_port) }
        set { cValue.sin6_port = newValue.bigEndian }
    }

    public var flowInfo: UInt32 {
        get { cValue.sin6_flowinfo }
        set { cValue.sin6_flowinfo = newValue }
    }

    public var scopeId: UInt32 {
        get { cValue.sin6_scope_id }
        set { cValue.sin6_scope_id = newValue }
    }

    public var segments:
        (
            UInt16, UInt16, UInt16, UInt16,
            UInt16, UInt16, UInt16, UInt16
        )
    {
        withUnsafeBytes(of: cValue.sin6_addr) { bytes in
            func segment(_ offset: Int) -> UInt16 {
                let high = unsafe UInt16(bytes[offset])
                let low = unsafe UInt16(bytes[offset + 1])
                return high << 8 | low
            }
            return (
                segment(0), segment(2), segment(4), segment(6),
                segment(8), segment(10), segment(12), segment(14)
            )
        }
    }

    public var octets:
        (
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8
        )
    {
        withUnsafeBytes(of: cValue.sin6_addr) { bytes in
            unsafe bytes.loadUnaligned(
                as: (
                    UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                    UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8
                ).self
            )
        }
    }

    public static var size: ISO.`9945`.Kernel.Socket.Address.Length {
        ISO.`9945`.Kernel.Socket.Address.Length(UInt(MemoryLayout<sockaddr_in6>.size))
    }
}

extension ISO.`9945`.Kernel.Socket.Address.IPv6 {

    public static func any(port: IETF.RFC.`768`.Port) -> Self {
        Self(port: port)
    }

    public static func loopback(port: IETF.RFC.`768`.Port) -> Self {
        var addr = Self(port: port)
        addr.cValue.sin6_addr = in6addr_loopback
        return addr
    }
}

extension ISO.`9945`.Kernel.Socket.Address.IPv6 {

    public var storage: ISO.`9945`.Kernel.Socket.Address.Storage {
        var result = ISO.`9945`.Kernel.Socket.Address.Storage()
        withUnsafePointer(to: cValue) { src in
            withUnsafeMutablePointer(to: &result.cValue) { dst in
                unsafe UnsafeMutableRawPointer(dst)
                    .copyMemory(from: src, byteCount: MemoryLayout<sockaddr_in6>.size)
            }
        }
        return result
    }
}
