#if Directory && Environment
    import Cardinal
    import Error
    import ISO_9945_C_Library
    import ISO_9945
    @testable import ISO_9945_Kernel_Directory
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
            #expect(current.span.indices.map { current.span[$0] } == buffer.prefix(count).map(UInt8.init(bitPattern:)))
            #expect(bytes == count)
            #expect(first == UInt8(ascii: "/"))
        }

        @Test(arguments: [Int.min, 0, 1, 2, 1024])
        func `the path is whole from any first capacity`(capacity: Int) throws {
            let current = try Working.current()
            let expected = unsafe current.withUnsafePointer { unsafe Swift::String(cString: $0) }
            let path = try unsafe Working.withPath(capacity: capacity) { path in
                unsafe Swift::String(cString: path)
            }

            #expect(path == expected)
        }

        @Test
        func `a path longer than the limit is refused`() {
            #expect(throws: Working.Error.self) {
                _ = try unsafe Working.withPath(capacity: 1, limit: 1) { _ in true }
            }
        }

        @Test
        func `an error of the path is told apart from one of the system`() {
            guard case .path = Working.Error.current(code: .posix(ENOENT)) else {
                Issue.record("expected an error of the path")
                return
            }
            #expect(Working.Error.current(code: .posix(EIO)) == .platform(Error::Error(code: .posix(EIO))))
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
