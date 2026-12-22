#if Directory && Environment
    import Cardinal
    import ISO_9945
    import ISO_9945_Kernel_Directory
    import String
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Working Tests` {

        typealias Working = ISO.`9945`.Kernel.Directory.Working

        @Test
        func `every way to ask for the working directory gives the same path`() throws {
            let current = try Working.current()
            let count = unsafe current.withUnsafePointer { unsafe Swift::String(cString: $0).utf8.count }

            var buffer = [CChar](repeating: 0, count: 4096)
            let written = try buffer.withUnsafeMutableBufferPointer { buffer in
                try unsafe Working.current(into: buffer)
            }
            let bytes = try Working.withCurrentBytes { $0.count }
            let first = try Working.withCurrentBytes { $0[0] }

            #expect(written == Cardinal(UInt(count)))
            #expect(bytes == count)
            #expect(first == UInt8(ascii: "/"))
        }

        @Test
        func `a buffer that cannot hold the path is refused`() {
            var empty: [CChar] = []
            var short: [CChar] = [0]

            _ = empty.withUnsafeMutableBufferPointer { buffer in
                #expect(throws: Working.Error.invalidBuffer) {
                    _ = try unsafe Working.current(into: buffer)
                }
            }
            _ = short.withUnsafeMutableBufferPointer { buffer in
                #expect(throws: Working.Error.self) {
                    _ = try unsafe Working.current(into: buffer)
                }
            }
        }
    }
#endif
