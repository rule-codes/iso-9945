#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Socket.Address.Info {

    @safe
    public struct List: ~Copyable {

        private let head: UnsafeMutablePointer<addrinfo>?

        internal init(head: UnsafeMutablePointer<addrinfo>?) {
            unsafe self.head = head
        }

        deinit {
            if let head = unsafe head {
                unsafe freeaddrinfo(head)
            }
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Info.List {

    public static func get(
        // swift-linter:disable:next raw concept
        // REASON: getaddrinfo's node text, a host name or numeric address handed to the C call; RFC_3986.URI.Host is a URI component, and swift-rfc-3986 would bring about a hundred packages into this kernel layer.
        host: String,
        service: String? = nil,
        hints: ISO.`9945`.Kernel.Socket.Address.Info.Hints = .init()
    ) throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> Self {
        var head: UnsafeMutablePointer<addrinfo>? = nil
        var constraints = unsafe addrinfo()
        unsafe constraints.ai_flags = Int32(hints.options)
        unsafe constraints.ai_family = Int32(hints.family)
        unsafe constraints.ai_socktype = hints.kind.map { Int32($0) } ?? 0
        unsafe constraints.ai_protocol = hints.protocol

        let code = host.withCString { hostPointer in
            unsafe withService(service) { servicePointer in
                withUnsafePointer(to: constraints) { hintsPointer in
                    unsafe getaddrinfo(hostPointer, servicePointer, hintsPointer, &head)
                }
            }
        }

        guard code == 0 else {
            let failure = ISO.`9945`.Kernel.Socket.Address.Info.Error(code: code)
            if let head = unsafe head {
                unsafe freeaddrinfo(head)
            }
            throw failure
        }
        return unsafe Self(head: head)
    }

    private static func withService<R>(
        _ service: String?,
        _ body: (UnsafePointer<CChar>?) -> R
    ) -> R {
        guard let service else { return body(nil) }
        return service.withCString { pointer in unsafe body(pointer) }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Info.List {

    public var entries: [ISO.`9945`.Kernel.Socket.Address.Info] {
        var result: [ISO.`9945`.Kernel.Socket.Address.Info] = []
        var node = unsafe head
        while let current = unsafe node {
            let value = unsafe current.pointee
            unsafe result.append(
                ISO.`9945`.Kernel.Socket.Address.Info(
                    family: ISO.`9945`.Kernel.Socket.Address.Family(rawValue: value.ai_family),
                    kind: ISO.`9945`.Kernel.Socket.Kind(rawValue: value.ai_socktype),
                    protocol: value.ai_protocol,
                    address: Self.address(of: value),
                    length: ISO.`9945`.Kernel.Socket.Address.Length(UInt(value.ai_addrlen)),
                    canonical: value.ai_canonname.map { unsafe String(cString: $0) }
                )
            )
            unsafe node = value.ai_next
        }
        return result
    }

    private static func address(of value: addrinfo) -> ISO.`9945`.Kernel.Socket.Address.Storage {
        var storage = ISO.`9945`.Kernel.Socket.Address.Storage()
        guard let source = unsafe value.ai_addr else { return storage }
        unsafe storage.withUnsafeMutableBytes { destination, capacity in
            let count = unsafe min(Int(value.ai_addrlen), Int(capacity))
            unsafe destination.copyMemory(from: UnsafeRawPointer(source), byteCount: count)
        }
        return storage
    }
}
