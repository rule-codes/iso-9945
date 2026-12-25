#if Environment && File
    @_spi(Syscall) import Error
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Test_Support
    @_spi(Syscall) import Path
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.Descriptor Tests` {}

    extension `ISO.9945.Kernel.Descriptor Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.Descriptor Tests`.Test.Unit {
        @Test
        func `invalid descriptor has correct raw value on POSIX`() {
            let invalidFd = ISO.`9945`.Kernel.Descriptor.invalid._rawValue
            #expect(invalidFd == -1)
        }

        @Test
        func `isValid returns false for invalid descriptor`() {
            let isValid = ISO.`9945`.Kernel.Descriptor.invalid.isValid
            #expect(!isValid)
        }

        @Test
        func `isValid returns true for valid descriptor`() throws {

            let path = KernelIOTest.makeTempPath(prefix: "valid-fd-test")
            defer { KernelIOTest.cleanup(path: path) }
            let fd = try KernelIOTest.open(at: path)
            let fdIsValid = fd.isValid
            #expect(fdIsValid)
        }

        @Test
        func `negative descriptors are invalid on POSIX`() {
            let minusOne = ISO.`9945`.Kernel.Descriptor(_raw: -1).isValid
            let minusHundred = ISO.`9945`.Kernel.Descriptor(_raw: -100).isValid
            let intMin = ISO.`9945`.Kernel.Descriptor(_raw: Int32.min).isValid
            #expect(!minusOne)
            #expect(!minusHundred)
            #expect(!intMin)
        }

        @Test
        func `a number given up stays open until its new owner closes it`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "taken-fd-test")
            defer { KernelIOTest.cleanup(path: path) }
            let number = try KernelIOTest.open(at: path).take()
            #expect(number >= 0)

            let adopted = ISO.`9945`.Kernel.Descriptor(_rawValue: number)
            #expect(try ISO.`9945`.Kernel.File.Seek.tell(adopted) == 0)
            try ISO.`9945`.Kernel.Close.close(adopted)
        }
    }
#endif
