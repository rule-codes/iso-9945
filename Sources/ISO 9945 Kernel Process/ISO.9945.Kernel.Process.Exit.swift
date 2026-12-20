internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process {

    public enum Exit {}
}

extension ISO.`9945`.Kernel.Process.Exit {

    public static func now(_ status: Int32) -> Never {
        _exit(status)
    }

    public static func normal(_ status: Int32) -> Never {
        exit(status)
    }
}
