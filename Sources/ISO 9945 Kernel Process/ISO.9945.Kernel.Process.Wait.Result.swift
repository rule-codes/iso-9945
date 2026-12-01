#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Process.Wait {

    public struct Result: Sendable, Equatable {

        public let pid: ISO.`9945`.Kernel.Process.ID

        public let status: ISO.`9945`.Kernel.Process.Status

        public init(pid: ISO.`9945`.Kernel.Process.ID, status: ISO.`9945`.Kernel.Process.Status) {
            self.pid = pid
            self.status = status
        }
    }
}
