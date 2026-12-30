#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    extension `ISO.9945.Kernel.Descriptor.Validity.Error Tests` {
        @Suite
        struct Cases {
            private typealias Failure = ISO.`9945`.Kernel.Descriptor.Validity.Error

            @Test
            func `each case says what went wrong`() {
                #expect(Failure.invalid.description == "invalid descriptor")
                #expect(Failure.limit(.process).description == "too many open files in process")
                #expect(Failure.limit(.system).description == "too many open files in system")
            }
        }
    }
#endif
