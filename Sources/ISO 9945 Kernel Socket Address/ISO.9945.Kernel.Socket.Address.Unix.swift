internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Socket.Address {

    public struct Unix: Sendable {
        internal var cValue: sockaddr_un

        public init() {
            self.cValue = sockaddr_un()
            self.cValue.sun_family = sa_family_t(truncatingIfNeeded: AF_UNIX)
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Unix {

    public var family: ISO.`9945`.Kernel.Socket.Address.Family {
        .unix
    }

    public static var size: ISO.`9945`.Kernel.Socket.Address.Length {
        ISO.`9945`.Kernel.Socket.Address.Length(UInt(MemoryLayout<sockaddr_un>.size))
    }

    public var length: ISO.`9945`.Kernel.Socket.Address.Length {
        let pathLength = withUnsafeBytes(of: cValue.sun_path) { bytes in
            unsafe bytes.prefix { $0 != 0 }.count
        }
        let terminated = Self.pathOffset &+ pathLength &+ 1
        return ISO.`9945`.Kernel.Socket.Address.Length(UInt(clamping: min(terminated, MemoryLayout<sockaddr_un>.size)))
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Unix {

    public var storage: ISO.`9945`.Kernel.Socket.Address.Storage {
        ISO.`9945`.Kernel.Socket.Address.Storage(copying: cValue)
    }
}
