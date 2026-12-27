internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Signal {

    public enum Mask {}
}

extension ISO.`9945`.Kernel.Signal.Mask {

    public static func change(
        _ how: How,
        signals: ISO.`9945`.Kernel.Signal.Set
    ) throws(ISO.`9945`.Kernel.Signal.Error) -> ISO.`9945`.Kernel.Signal.Set {
        var previous = ISO.`9945`.Kernel.Signal.Set()

        let error = unsafe signals.withUnsafePointer { setPtr in
            unsafe pthread_sigmask(how.rawValue, setPtr, &previous.storage)
        }

        guard error == 0 else {
            throw .mask(.posix(error))
        }

        return previous
    }

    public static func pending() throws(ISO.`9945`.Kernel.Signal.Error) -> ISO.`9945`.Kernel.Signal.Set {
        var set = ISO.`9945`.Kernel.Signal.Set()

        guard unsafe sigpending(&set.storage) == 0 else {
            throw .mask(Error::Error.Code.captureErrno())
        }

        return set
    }
}
