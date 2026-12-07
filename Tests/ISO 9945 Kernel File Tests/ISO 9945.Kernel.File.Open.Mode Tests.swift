#if File
    import Error
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.File.Open.Mode Tests` {}

    extension `ISO.9945.Kernel.File.Open.Mode Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.File.Open.Mode Tests`.Test.Unit {
        @Test
        func `explicit init sets read/write fields`() {
            let mode = ISO.`9945`.Kernel.File.Open.Mode(read: true, write: false)
            #expect(mode.read == true)
            #expect(mode.write == false)
        }

        @Test
        func `.read constant is read-only`() {
            let mode = ISO.`9945`.Kernel.File.Open.Mode.read
            #expect(mode.read == true)
            #expect(mode.write == false)
        }

        @Test
        func `.write constant is write-only`() {
            let mode = ISO.`9945`.Kernel.File.Open.Mode.write
            #expect(mode.read == false)
            #expect(mode.write == true)
        }

        @Test
        func `.readWrite constant is read+write`() {
            let mode = ISO.`9945`.Kernel.File.Open.Mode.readWrite
            #expect(mode.read == true)
            #expect(mode.write == true)
        }
    }

    extension `ISO.9945.Kernel.File.Open.Mode Tests`.Test.Unit {
        @Test
        func `Mode is Sendable`() {
            let mode: any Sendable = ISO.`9945`.Kernel.File.Open.Mode.read
            #expect(mode is ISO.`9945`.Kernel.File.Open.Mode)
        }

        @Test
        func `Mode is Equatable`() {
            let a = ISO.`9945`.Kernel.File.Open.Mode(read: true, write: false)
            let b = ISO.`9945`.Kernel.File.Open.Mode(read: true, write: false)
            let c = ISO.`9945`.Kernel.File.Open.Mode(read: false, write: true)
            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Mode is Hashable`() {
            var set = Set<ISO.`9945`.Kernel.File.Open.Mode>()
            set.insert(.read)
            set.insert(.write)
            set.insert(.read)
            #expect(set.count == 2)
        }
    }

    extension `ISO.9945.Kernel.File.Open.Mode Tests`.Test.`Edge Case` {
        @Test
        func `.read and .write are distinct modes`() {
            #expect(ISO.`9945`.Kernel.File.Open.Mode.read != ISO.`9945`.Kernel.File.Open.Mode.write)
        }

        @Test
        func `.readWrite combines both flags`() {
            let rw = ISO.`9945`.Kernel.File.Open.Mode.readWrite
            #expect(rw.read && rw.write)
        }

        @Test
        func `empty mode has neither flag set`() {
            let empty = ISO.`9945`.Kernel.File.Open.Mode(read: false, write: false)
            #expect(!empty.read)
            #expect(!empty.write)
        }
    }
#endif
