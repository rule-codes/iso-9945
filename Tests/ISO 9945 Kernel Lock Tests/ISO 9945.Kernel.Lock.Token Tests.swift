#if Lock
    import Error
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.Lock.Token Tests` {}

    extension `ISO.9945.Kernel.Lock.Token Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.Lock.Token Tests`.Test.Unit {
        @Test
        func `withExclusive exists`() {

            typealias WithExclusiveType = (
                borrowing ISO.`9945`.Kernel.Descriptor,
                ISO.`9945`.Kernel.Lock.Range,
                ISO.`9945`.Kernel.Lock.Acquire,
                () throws -> Void
            ) throws -> Void

        }

        @Test
        func `withShared exists`() {

            typealias WithSharedType = (
                borrowing ISO.`9945`.Kernel.Descriptor,
                ISO.`9945`.Kernel.Lock.Range,
                ISO.`9945`.Kernel.Lock.Acquire,
                () throws -> Void
            ) throws -> Void

        }
    }
#endif
