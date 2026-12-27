import Error
@_spi(Syscall) import ISO_9945
import ISO_9945_C_Library
@_spi(Syscall) import ISO_9945_Kernel_Poll
import Testing

@Suite
struct `ISO.9945.Kernel.Poll Tests` {

    typealias Poll = ISO.`9945`.Kernel.Poll

    static func pipe() -> (read: Int32, write: Int32) {
        var ends: [Int32] = [-1, -1]
        let result = ends.withUnsafeMutableBufferPointer { unsafe ISO_9945_C_Library.pipe($0.baseAddress!) }
        precondition(result == 0)
        return (ends[0], ends[1])
    }

    @Test
    func `a pipe becomes readable when written and hangs up when its writer closes`() throws {
        let ends = Self.pipe()
        let reader = ISO.`9945`.Kernel.Descriptor(_rawValue: ends.read)
        var entries = [Poll.Entry(reader, requested: .input)]

        #expect(try Poll.poll(&entries, timeout: 0) == 0)
        #expect(entries[0].returned == [])

        var byte: UInt8 = 1
        #expect(unsafe write(ends.write, &byte, 1) == 1)
        #expect(try Poll.poll(&entries, timeout: 0) == 1)
        #expect(entries[0].returned == .input)

        _ = close(ends.write)
        #expect(try Poll.poll(&entries, timeout: 0) == 1)
        #expect(entries[0].returned.contains(.hangUp))
    }

    @Test
    func `what an entry asks for can be changed`() {
        let ends = Self.pipe()
        let reader = ISO.`9945`.Kernel.Descriptor(_rawValue: ends.read)
        let writer = ISO.`9945`.Kernel.Descriptor(_rawValue: ends.write)
        var entry = Poll.Entry(reader, requested: .input)

        entry.requested = [.output, .priority]
        entry.descriptor = writer._rawValue

        #expect(entry.requested == [.output, .priority])
        #expect(entry.descriptor == ends.write)
        #expect(Int16(Poll.Events.input) == Poll.Events.input.rawValue)
    }

    @Test
    func `polling nothing finds nothing`() throws {
        var entries: [Poll.Entry] = []
        #expect(try Poll.poll(&entries, timeout: 0) == 0)
    }

    #if os(Linux)
        private static var openFileLimit: Int {
            var limit = rlimit()
            _ = unsafe getrlimit(__rlimit_resource_t(RLIMIT_NOFILE.rawValue), &limit)
            return Int(clamping: limit.rlim_cur)
        }

        @Test(.enabled(if: openFileLimit < 1 << 24, "the entries would not fit in memory"))
        func `polling more entries than files may be open is refused`() {
            let ends = Self.pipe()
            _ = close(ends.write)
            let reader = ISO.`9945`.Kernel.Descriptor(_rawValue: ends.read)
            var entries = [Poll.Entry](repeating: Poll.Entry(reader, requested: .input), count: Self.openFileLimit + 1)
            #expect(throws: Error::Error.self) { _ = try Poll.poll(&entries, timeout: 0) }
        }
    #endif
}
