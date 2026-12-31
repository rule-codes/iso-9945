internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process.Status {

    public struct Exit: Sendable {
        let status: ISO.`9945`.Kernel.Process.Status
        init(_ status: ISO.`9945`.Kernel.Process.Status) { self.status = status }
    }
}

extension ISO.`9945`.Kernel.Process.Status.Exit {

    public var code: Int32? {
        guard status.exited else { return nil }
        return swift_WEXITSTATUS(Int32(status))
    }
}

extension ISO.`9945`.Kernel.Process.Status.Exit: Swift.Equatable {}
extension ISO.`9945`.Kernel.Process.Status.Exit: Swift.Hashable {}
