internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process.Status {

    public struct Stop: Sendable {
        let status: ISO.`9945`.Kernel.Process.Status
        init(_ status: ISO.`9945`.Kernel.Process.Status) { self.status = status }
    }
}

extension ISO.`9945`.Kernel.Process.Status.Stop {

    public var signal: ISO.`9945`.Kernel.Signal.Number? {
        guard status.stopped else { return nil }
        return ISO.`9945`.Kernel.Signal.Number(rawValue: swift_WSTOPSIG(Int32(status)))
    }
}

extension ISO.`9945`.Kernel.Process.Status.Stop: Swift.Equatable {}
extension ISO.`9945`.Kernel.Process.Status.Stop: Swift.Hashable {}
