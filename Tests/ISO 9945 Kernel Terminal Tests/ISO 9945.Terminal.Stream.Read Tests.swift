#if Terminal
    @_spi(Syscall) import Error
    import ISO_9945_Kernel_Test_Support
    @_spi(Syscall) import Path
    import Tagged
    import Terminal
    import Testing

    enum `Terminal.Stream.Read Tests` {}

    extension `Terminal.Stream.Read Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension `Terminal.Stream.Read Tests`.Test.Integration {

        #if File
            @Test
            func `Read returns 0 on EOF when write end closed`() throws {
                let descriptors = try ISO.`9945`.Kernel.Pipe.pipe()

                let readEnd = try ISO.`9945`.Kernel.Pipe.Close.write(descriptors)

                var buffer = [UInt8](repeating: 0, count: 16)
                let bytesRead = try buffer.withUnsafeMutableBytes { ptr in
                    try unsafe ISO.`9945`.Kernel.IO.Read.read(readEnd, into: ptr)
                }

                #expect(bytesRead == 0)

            }
        #endif

        @Test
        func `reading nothing from standard output gives no bytes or a refusal`() {
            var byte: UInt8 = 0
            withUnsafeMutableBytes(of: &byte) { buffer in
                let empty = unsafe UnsafeMutableRawBufferPointer(start: buffer.baseAddress, count: 0)
                do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                    let count = try unsafe ISO.`9945`.Kernel.IO.Read.read(.stdout, into: empty)
                    #expect(count == 0)
                } catch {
                    #expect(!error.description.isEmpty)
                }
            }
        }

    }
#endif
