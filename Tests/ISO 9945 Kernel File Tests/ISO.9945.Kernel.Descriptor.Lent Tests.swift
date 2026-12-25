#if File
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Test_Support
    import Tagged
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Descriptor.Lent Tests` {

        @Test
        func `a lent read end gives the bytes of the pipe`() throws {
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            let lent = ISO.`9945`.Kernel.Descriptor.Lent(pipe.read)
            let written = try [UInt8(1), 2, 3].withUnsafeBytes { bytes in
                try unsafe ISO.`9945`.Kernel.IO.Write.write(pipe.write, from: bytes)
            }
            #expect(written == 3)

            var chunk = [Byte](repeating: Byte(bitPattern: 0), count: 16)
            var span = chunk.mutableSpan
            let count = try ISO.`9945`.Kernel.IO.Read.read(lent, into: &span)

            #expect(count == 3)
            #expect(chunk.prefix(3).map(\.bitPattern) == [1, 2, 3])
        }

        @Test
        func `a lent descriptor is duplicated at or above the number asked for`() throws {
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            let lent = ISO.`9945`.Kernel.Descriptor.Lent(pipe.read)
            let duplicate = try ISO.`9945`.Kernel.Descriptor.Duplicate.duplicate(lent, minimum: 100)
            let number = duplicate._rawValue
            #expect(number >= 100)
        }

        @Test
        func `standard input is lent apart from standard output`() {
            #expect(ISO.`9945`.Kernel.Descriptor.Lent.standardInput != .standardOutput)
        }
    }
#endif
