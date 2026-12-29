#if File
    import ISO_9945_Kernel_File
    import Testing

    @Suite struct `ISO.9945.Kernel.IO.Vector.Lent Tests` {
        typealias Vector = ISO.`9945`.Kernel.IO.Vector

        @Test
        func `lent segments are written and read in order`() throws {
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            var first: [UInt8] = [1, 2]
            var second: [UInt8] = [3, 4, 5]
            let written = try first.withUnsafeMutableBytes { first in
                try second.withUnsafeMutableBytes { second in
                    let segments = unsafe [Vector.Segment(first), Vector.Segment(second)]
                    return try segments.withUnsafeBufferPointer { try unsafe Vector.write(pipe.write, from: $0) }
                }
            }
            #expect(written == 5)
            var room: [UInt8] = [0, 0, 0, 0]
            var rest: [UInt8] = [0, 0, 0, 0]
            let count = try room.withUnsafeMutableBytes { room in
                try rest.withUnsafeMutableBytes { rest in
                    let segments = unsafe [Vector.Segment(room), Vector.Segment(rest)]
                    return try segments.withUnsafeBufferPointer { try unsafe Vector.read(pipe.read, into: $0) }
                }
            }
            #expect(count == 5)
            #expect(room == [1, 2, 3, 4])
            #expect(rest == [5, 0, 0, 0])
        }

        @Test
        func `lent segments are refused by the wrong end of a pipe`() throws {
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            var byte: [UInt8] = [0]
            byte.withUnsafeMutableBytes { byte in
                let segments = unsafe [Vector.Segment(byte)]
                segments.withUnsafeBufferPointer { segments in
                    #expect(throws: ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)) {
                        try unsafe Vector.read(pipe.write, into: segments)
                    }
                    #expect(throws: ISO.`9945`.Kernel.IO.Write.Error.handle(.invalid)) {
                        try unsafe Vector.write(pipe.read, from: segments)
                    }
                }
            }
        }
    }
#endif
