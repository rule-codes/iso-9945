internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process.Status {

    public struct Core: Sendable {
        let status: ISO.`9945`.Kernel.Process.Status
        init(_ status: ISO.`9945`.Kernel.Process.Status) { self.status = status }
    }
}

extension ISO.`9945`.Kernel.Process.Status.Core {

    public var dumped: Bool {
        guard status.signaled else { return false }

        return swift_WCOREDUMP(Int32(status)) != 0
    }
}

extension ISO.`9945`.Kernel.Process.Status.Core: Swift.Equatable {}
extension ISO.`9945`.Kernel.Process.Status.Core: Swift.Hashable {}
