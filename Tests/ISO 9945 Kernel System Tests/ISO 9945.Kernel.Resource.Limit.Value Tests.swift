#if os(Linux)
    import Error
    @testable import ISO_9945_Kernel_System
    import Testing

    @Suite
    struct `ISO 9945.Kernel.Resource.Limit.Value Tests` {
        @Test
        func `a code maps to an error with a description`() {
            typealias Failure = ISO.`9945`.Kernel.Resource.Limit.Error
            #expect(Failure(code: .EINVAL) == .invalid)
            #expect(Failure(code: .EPERM) == .permission)
            #expect(!Failure(code: .EIO).description.isEmpty)
        }
    }
#endif
