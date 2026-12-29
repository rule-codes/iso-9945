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
        func `the bytes of a variable are its value`() throws {
            let name: [UInt8] = Array("ISO_9945_VALUE_BYTES".utf8) + [0]
            let value: [UInt8] = Array("some value".utf8) + [0]
            let found = try name.withUnsafeBufferPointer { name in
                try value.withUnsafeBufferPointer { value in
                    try unsafe Environment.set(name.baseAddress!, to: value.baseAddress!)
                }
                defer { try? unsafe Environment.unset(name.baseAddress!) }
                return unsafe Environment.withValueBytes(name.baseAddress!) { bytes in bytes.indices.map { bytes[$0] } }
            }

            #expect(found == Array("some value".utf8))
        }

        @Test
        func `a permission code is told apart`() {
            #expect(Environment.Error(code: .EPERM) != Environment.Error(code: .EIO))
        }

        @Test
        func `each entry knows the length of its name and value`() {
            var entries = Environment.entries()
            while let entry = entries.next() {
                #expect(entry.nameLength >= 0)
                #expect(entry.valueLength >= 0)
            }
        }
    }
#endif
