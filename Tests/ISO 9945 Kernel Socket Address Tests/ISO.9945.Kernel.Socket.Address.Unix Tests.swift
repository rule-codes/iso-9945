import ISO_9945_Kernel_Test_Support
import Testing

@Suite struct `ISO.9945.Kernel.Socket.Address.Unix Tests` {
    typealias Unix = ISO.`9945`.Kernel.Socket.Address.Unix

    @Test
    func `a path fits when its terminator fits too`() throws {
        let longest = Unix.Path(String(repeating: "a", count: Unix.pathCapacity - 1))
        let address = try Unix(path: longest)
        #expect(address.path == longest)
        #expect(address.length == Unix.size)
        #expect(address.storage.unix?.path == longest)

        let count = Unix.pathCapacity
        #expect(throws: Unix.Error.pathTooLong(length: count, capacity: count)) {
            try Unix(path: Unix.Path(String(repeating: "a", count: count)))
        }
    }

    @Test
    func `the length counts the path and its terminator`() throws {
        let empty = try Unix(path: .empty)
        let one = try Unix(path: "a")
        #expect(UInt(one.length) == UInt(empty.length) + 1)
        #expect(UInt(Unix.size) == UInt(empty.length) + UInt(Unix.pathCapacity) - 1)
        #expect(Unix().length == empty.length)
    }

    @Test
    func `a path that fills its field without a terminator ends with the field`() throws {
        let start = Int(clamping: UInt(try Unix(path: .empty).length)) - 1
        var storage = try Unix(path: "a").storage
        unsafe storage.withUnsafeMutableBytes { bytes, _ in
            for offset in start..<start + Unix.pathCapacity {
                unsafe bytes.storeBytes(of: 0x62, toByteOffset: offset, as: UInt8.self)
            }
        }
        let address = try #require(storage.unix)
        #expect(address.path == Unix.Path(String(repeating: "b", count: Unix.pathCapacity)))
        #expect(address.length == Unix.size)
    }
}
