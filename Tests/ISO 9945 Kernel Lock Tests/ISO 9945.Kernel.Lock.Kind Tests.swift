#if Lock
    import ISO_9945_Kernel_Test_Support
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.Lock.Kind Tests` {}

    extension `ISO.9945.Kernel.Lock.Kind Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.Lock.Kind Tests`.Test.Unit {
        @Test
        func `shared case exists`() {
            let kind = ISO.`9945`.Kernel.Lock.Kind.shared
            if case .shared = kind {

            } else {
                Issue.record("Expected .shared case")
            }
        }

        @Test
        func `exclusive case exists`() {
            let kind = ISO.`9945`.Kernel.Lock.Kind.exclusive
            if case .exclusive = kind {

            } else {
                Issue.record("Expected .exclusive case")
            }
        }
    }

    extension `ISO.9945.Kernel.Lock.Kind Tests`.Test.Unit {
        @Test
        func `Kind is Sendable`() {
            let kind: any Sendable = ISO.`9945`.Kernel.Lock.Kind.shared
            #expect(kind is ISO.`9945`.Kernel.Lock.Kind)
        }

        @Test
        func `Kind is Equatable`() {
            let a = ISO.`9945`.Kernel.Lock.Kind.shared
            let b = ISO.`9945`.Kernel.Lock.Kind.shared
            let c = ISO.`9945`.Kernel.Lock.Kind.exclusive
            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Kind is Hashable`() {
            var set = Set<ISO.`9945`.Kernel.Lock.Kind>()
            set.insert(.shared)
            set.insert(.exclusive)
            set.insert(.shared)
            #expect(set.count == 2)
        }
    }

    extension `ISO.9945.Kernel.Lock.Kind Tests`.Test.`Edge Case` {
        @Test
        func `shared and exclusive are distinct`() {
            let shared = ISO.`9945`.Kernel.Lock.Kind.shared
            let exclusive = ISO.`9945`.Kernel.Lock.Kind.exclusive
            #expect(shared != exclusive)
        }

        @Test
        func `hash values for different kinds are different`() {
            let sharedHash = ISO.`9945`.Kernel.Lock.Kind.shared.hashValue
            let exclusiveHash = ISO.`9945`.Kernel.Lock.Kind.exclusive.hashValue
            #expect(sharedHash != exclusiveHash)
        }
    }
#endif
