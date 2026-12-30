internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel {

    public struct Name: Sendable, Hashable {

        public var system: Swift::String

        public var node: Swift::String

        public var release: Swift::String

        public var machine: Swift::String

        public init(
            system: Swift::String,
            node: Swift::String,
            release: Swift::String,
            machine: Swift::String
        ) {
            self.system = system
            self.node = node
            self.release = release
            self.machine = machine
        }
    }
}

extension ISO.`9945`.Kernel.Name {

    public static var current: Self? {
        var buf = utsname()
        guard unsafe uname(&buf) == 0 else { return nil }

        return Self(
            system: Swift::String(field: buf.sysname),
            node: Swift::String(field: buf.nodename),
            release: Swift::String(field: buf.release),
            machine: Swift::String(field: buf.machine)
        )
    }
}

extension Swift::String {

    fileprivate init(field: some Any) {
        self = withUnsafeBytes(of: field) { bytes in
            unsafe Swift::String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        }
    }
}
