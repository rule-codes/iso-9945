internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process.Status {

    public enum Classification: Sendable, Equatable {

        case exited(code: Int32)

        case signaled(signal: ISO.`9945`.Kernel.Signal.Number, Bool)

        case stopped(signal: ISO.`9945`.Kernel.Signal.Number)

        case continued
    }

    public var classification: Classification? {
        if exited, let code = exit.code {
            return .exited(code: code)
        }
        if signaled, let signal = terminating.signal {
            return .signaled(signal: signal, core.dumped)
        }
        if stopped, let signal = stop.signal {
            return .stopped(signal: signal)
        }
        if continued {
            return .continued
        }
        return nil
    }
}

extension ISO.`9945`.Kernel.Process.Status.Classification: Swift.Hashable {}
