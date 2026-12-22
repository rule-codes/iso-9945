#if Environment
    import ISO_9945_Kernel_Test_Support
    import Testing

    import ISO_9945_C_Library

    @testable import ISO_9945_Kernel_Environment

    @Suite
    struct `ISO 9945.Kernel.Environment.Error Tests` {
        @Test
        func `the current error keeps a refused permission apart`() {
            errno = EPERM
            let error = ISO.`9945`.Kernel.Environment.Error.current()
            guard case .permission = error else {
                Issue.record("\(error)")
                return
            }
        }
    }
#endif
