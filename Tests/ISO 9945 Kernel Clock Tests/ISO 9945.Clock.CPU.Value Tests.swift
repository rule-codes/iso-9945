#if Clock
    import Clock
    import ISO_9945_Kernel_Clock
    import Testing

    @Suite
    struct `ISO 9945.Clock.CPU.Value Tests` {
        @Test
        func `the processor time of the process does not run backwards`() {
            let first = Clock.CPU.Process.now()
            let second = Clock.CPU.Process.now()
            #expect(first <= second)
        }
    }
#endif
