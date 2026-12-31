internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process.Wait.Options {

    public struct No: Sendable {

        public init() {}
    }
}

extension ISO.`9945`.Kernel.Process.Wait.Options.No {

    public var hang: ISO.`9945`.Kernel.Process.Wait.Options {
        ISO.`9945`.Kernel.Process.Wait.Options(rawValue: WNOHANG)
    }

    public var wait: ISO.`9945`.Kernel.Process.Wait.Options {
        ISO.`9945`.Kernel.Process.Wait.Options(rawValue: WNOWAIT)
    }
}

extension ISO.`9945`.Kernel.Process.Wait.Options.No: Swift.Equatable {}
extension ISO.`9945`.Kernel.Process.Wait.Options.No: Swift.Hashable {}
