extension ISO.`9945`.Kernel {

    public enum Interrupt: Swift::Error, Sendable, Hashable {

        case occurred

        case cancelled
    }
}

@available(*, deprecated, message: "Use ISO.`9945`.Kernel.Interrupt.")
public typealias Interrupt = ISO.`9945`.Kernel.Interrupt

extension ISO.`9945`.Kernel.Interrupt: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .occurred:
            return "interrupted"

        case .cancelled:
            return "cancelled"
        }
    }
}
