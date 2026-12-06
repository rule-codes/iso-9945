extension ISO.`9945`.Kernel {

    public enum Syscall {}
}

@available(*, deprecated, message: "Use ISO.`9945`.Kernel.Syscall.")
public typealias Syscall = ISO.`9945`.Kernel.Syscall

extension ISO.`9945`.Kernel.Syscall {

    @discardableResult
    @inlinable
    public static func require<E: Swift::Error, T>(
        _ value: T,
        _ rule: Rule<T>,
        orThrow makeError: @autoclosure () -> E
    ) throws(E) -> T {
        guard rule.check(value) else { throw makeError() }
        return value
    }
}

extension ISO.`9945`.Kernel.Syscall {

    /// The count a call returns, which a failed call gives as a negative number.
    @inlinable
    public static func count<E: Swift::Error>(
        _ value: some BinaryInteger,
        orThrow makeError: @autoclosure () -> E
    ) throws(E) -> Cardinal {
        guard value >= 0 else { throw makeError() }
        return Cardinal(UInt(value))
    }
}
