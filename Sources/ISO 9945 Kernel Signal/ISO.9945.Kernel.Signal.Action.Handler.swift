public import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Signal.Action {

    @unsafe
    public enum Handler: Sendable {

        case `default`

        case ignore

        case custom(@convention(c) (Int32) -> Void)

        @unsafe
        case customInfo(
            @convention(c) (Int32, UnsafeMutablePointer<siginfo_t>?, UnsafeMutableRawPointer?) ->
                Void
        )
    }
}
