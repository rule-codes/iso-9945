#if !os(Windows)
    import Cardinal
    import Error
    import ISO_9945_C_Library
    import ISO_9945_Kernel_System
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Resource.Usage Tests` {
        typealias Usage = ISO.`9945`.Kernel.Resource.Usage

        @Test
        func `work raises the user time`() throws {
            let before = try Usage.get(.process)
            var state: UInt64 = 1
            var after = before
            while after.user == before.user {
                for step in 0..<1_000_000 as Range<UInt64> { state = state &* 6_364_136_223_846_793_005 &+ step }
                after = try Usage.get(.process)
            }
            #expect(state != 0)
            #expect(after.user > before.user)
            #expect(after.system >= before.system)
        }

        @Test
        func `the peak is counted in bytes`() throws {
            #expect(try Usage.get(.process).peak > Cardinal(UInt(1_048_576)))
        }

        @Test
        func `touching new memory raises the minor faults`() throws {
            let page = Int(getpagesize())
            let count = 64 * 1_048_576
            let before = try Usage.get(.process)
            let region = UnsafeMutableRawBufferPointer.allocate(byteCount: count, alignment: page)
            defer { unsafe region.deallocate() }
            for offset in stride(from: 0, to: count, by: page) {
                unsafe region.storeBytes(of: 1, toByteOffset: offset, as: UInt8.self)
            }
            let after = try Usage.get(.process)
            #expect(after.faults.minor > before.faults.minor)
            #expect(after.faults.major >= before.faults.major)
        }

        @Test(.bug("https://github.com/rule-codes/Issues/issues/433"))
        func `waiting does not lower the switch counts`() throws {
            let before = try Usage.get(.process)
            _ = usleep(2_000)
            let after = try Usage.get(.process)
            #if canImport(Darwin)
                #expect(after.switches.voluntary >= before.switches.voluntary)
            #else
                #expect(after.switches.voluntary > before.switches.voluntary)
                #expect(after.switches.involuntary >= before.switches.involuntary)
            #endif
        }

        @Test
        func `an unknown scope is refused`() {
            #expect(throws: Error::Error.self) { try Usage.get(Usage.Scope(rawValue: 77)) }
        }
    }
#endif
