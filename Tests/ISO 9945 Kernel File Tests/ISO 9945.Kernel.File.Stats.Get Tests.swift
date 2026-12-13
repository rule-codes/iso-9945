#if File && canImport(Darwin)
    import Darwin
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_Test_Support
    import Tagged
    import Testing

    extension ISO.`9945`.Kernel.File.Stats {
        @Suite
        struct `Get Test` {
            @Suite struct `Edge Case` {}
        }
    }

    extension ISO.`9945`.Kernel.File.Stats.`Get Test`.`Edge Case` {
        @Test
        func `a descriptor whose device number is negative stats without trapping`() throws {
            let raw = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
            try #require(raw >= 0)
            let socket = ISO.`9945`.Kernel.Descriptor(_rawValue: raw)

            let stats = try ISO.`9945`.Kernel.File.Stats.get(descriptor: socket)

            #expect(stats.device.rawValue == UInt64(UInt32(bitPattern: -1)))
        }
    }
#endif
