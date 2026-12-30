#if Environment && File
    @_spi(Syscall) import Error
    import ISO_9945_Kernel_Test_Support
    @_spi(Syscall) import Path
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.Close Tests` {}

    extension `ISO.9945.Kernel.Close Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.Close Tests`.Test.Unit {
        @Test
        func `close succeeds on valid descriptor`() throws {
            let path = KernelIOTest.makeTempPath(prefix: "close-test")
            defer { KernelIOTest.cleanup(path: path) }
            let fd = try KernelIOTest.open(at: path)

            try ISO.`9945`.Kernel.Close.close(fd)
        }

        @Test
        func `close throws on invalid descriptor`() {
            #expect(throws: ISO.`9945`.Kernel.Close.Error.self) {
                try ISO.`9945`.Kernel.Close.close(.invalid)
            }
        }
    }

    extension `ISO.9945.Kernel.Close Tests`.Test.`Edge Case` {
        @Test
        func `close throws on negative descriptor`() {
            #expect(throws: ISO.`9945`.Kernel.Close.Error.self) {
                try ISO.`9945`.Kernel.Close.close(ISO.`9945`.Kernel.Descriptor(_raw: -100))
            }
        }

        @Test
        func `close throws for a number that is not open`() {
            #expect(throws: ISO.`9945`.Kernel.Close.Error.platform(.init(code: .EBADF))) {
                try ISO.`9945`.Kernel.Close.close(ISO.`9945`.Kernel.Descriptor(_raw: .max))
            }
        }

        @Test(arguments: [Error::Error.Code.EBADF, .EINTR, .EIO])
        func `an error keeps the number it was made from`(code: Error::Error.Code) {
            #expect(ISO.`9945`.Kernel.Close.Error(code: code).code == code)
        }
    }
#endif
