#if Clock
    import ISO_9945_Kernel_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension Clock.Monotonic {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension Clock.Monotonic.Test.Unit {
        @Test(.hang)
        func `POSIX.1-2024 CLOCK_MONOTONIC never reads an earlier instant`() {
            let first = Clock.Monotonic.now
            let second = Clock.Monotonic.now
            #expect(first.offset >= .zero)
            #expect(second >= first)
        }
    }
#endif
