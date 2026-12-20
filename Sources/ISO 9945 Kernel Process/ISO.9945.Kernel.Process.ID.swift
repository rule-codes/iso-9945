internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Process.ID {

    public static var current: Self {
        Self(ISO_9945_C_Library::getpid())
    }

    public static var parent: Self {
        Self(ISO_9945_C_Library::getppid())
    }
}
