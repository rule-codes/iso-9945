#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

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

        let capacity = MemoryLayout.size(ofValue: buf.sysname)
        let system = withUnsafePointer(to: &buf.sysname) {
            unsafe $0.withMemoryRebound(to: CChar.self, capacity: capacity) {
                unsafe Swift::String(cString: $0)
            }
        }
        let node = withUnsafePointer(to: &buf.nodename) {
            unsafe $0.withMemoryRebound(to: CChar.self, capacity: capacity) {
                unsafe Swift::String(cString: $0)
            }
        }
        let release = withUnsafePointer(to: &buf.release) {
            unsafe $0.withMemoryRebound(to: CChar.self, capacity: capacity) {
                unsafe Swift::String(cString: $0)
            }
        }
        let machine = withUnsafePointer(to: &buf.machine) {
            unsafe $0.withMemoryRebound(to: CChar.self, capacity: capacity) {
                unsafe Swift::String(cString: $0)
            }
        }
        return Self(system: system, node: node, release: release, machine: machine)
    }
}
