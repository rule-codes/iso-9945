#if !os(Windows)
    import Error
    import ISO_9945_C_Library
    import ISO_9945_Kernel_System
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Resource.Limit.Error Tests` {
        @Test
        func `each case says what went wrong`() {
            typealias Failure = ISO.`9945`.Kernel.Resource.Limit.Error
            let cause = Error::Error(code: .posix(EIO))
            #expect(Failure.invalid.description == "invalid resource limit")
            #expect(Failure.permission.description == "permission denied")
            #expect(Failure.platform(cause).description == "\(cause)")
        }
    }
#endif
