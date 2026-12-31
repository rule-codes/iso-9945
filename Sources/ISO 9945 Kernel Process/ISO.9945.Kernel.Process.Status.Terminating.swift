internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process.Status {

    public struct Terminating: Sendable {
        let status: ISO.`9945`.Kernel.Process.Status
        init(_ status: ISO.`9945`.Kernel.Process.Status) { self.status = status }
    }
}

extension ISO.`9945`.Kernel.Process.Status.Terminating {

    public var signal: ISO.`9945`.Kernel.Signal.Number? {
        guard status.signaled else { return nil }
        return ISO.`9945`.Kernel.Signal.Number(rawValue: swift_WTERMSIG(Int32(status)))
    }
}

extension ISO.`9945`.Kernel.Process.Status.Terminating: Swift.Equatable {}
extension ISO.`9945`.Kernel.Process.Status.Terminating: Swift.Hashable {}
