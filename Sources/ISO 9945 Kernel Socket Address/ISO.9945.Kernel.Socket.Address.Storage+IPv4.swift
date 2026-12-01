#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Socket.Address.Storage {

    public var ipv4: ISO.`9945`.Kernel.Socket.Address.IPv4? {
        guard family == .inet else { return nil }
        var result = ISO.`9945`.Kernel.Socket.Address.IPv4()
        unsafe withUnsafeBytes { source, capacity in
            Swift::withUnsafeMutableBytes(of: &result.cValue) { destination in
                let count = min(MemoryLayout<sockaddr_in>.size, Int(capacity))
                unsafe destination.copyMemory(
                    from: UnsafeRawBufferPointer(start: source, count: count)
                )
            }
        }
        return result
    }
}
