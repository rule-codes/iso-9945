#if Environment && os(Linux)
    import Error
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) @testable import ISO_9945_Kernel_Environment
    import Testing

    private typealias Environment = ISO.`9945`.Kernel.Environment

    @Suite
    struct `ISO 9945.Kernel.Environment.Value Tests` {
        @Test
        func `a missing variable gives no bytes`() {
            let name: [UInt8] = Array("ISO_9945_SURELY_UNSET".utf8) + [0]
            let length = name.withUnsafeBufferPointer { buffer in
                unsafe Environment.withValueBytes(buffer.baseAddress!) { $0.count }
            }
            #expect(length == nil)
        }

        @Test
        func `a permission code is told apart`() {
            #expect(Environment.Error(code: .EPERM) != Environment.Error(code: .EIO))
        }
    }
#endif
