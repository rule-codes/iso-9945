import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

@testable @_spi(Syscall) import ISO_9945_Kernel_Memory

@Suite
struct `ISO 9945.Kernel.Memory.Map.Hint Tests` {
    @Test
    func `a freed address serves as the hint of the next mapping`() throws {
        let pageSize = Memory.Address.Count(Memory.Page.size.underlying.rawValue)
        let first = try Memory.Map.Anonymous.map(length: pageSize)
        let hint = first.base
        try Memory.Map.unmap(first)

        let second = try Memory.Map.map(
            addr: hint,
            length: pageSize,
            protection: .readWrite,
            flags: .private | .anonymous
        )
        defer { try? Memory.Map.unmap(addr: second, length: pageSize) }
        #expect(second.bitPattern != 0)
    }

    @Test
    func `a fixed mapping without an address is refused`() {
        #expect(throws: Memory.Map.Error.map(.posix(EINVAL))) {
            _ = try Memory.Map.map(
                length: Memory.Address.Count(Memory.Page.size.underlying.rawValue),
                protection: .readWrite,
                flags: .private | .anonymous | .fixed
            )
        }
    }

    @Test
    func `shared memory opened for neither reading nor writing is refused`() {
        #expect(throws: Memory.Shared.Error.self) {
            _ = try "/iso-9945-refused".withCString { name throws(Memory.Shared.Error) in
                try unsafe Memory.Shared.shm_open(name: name, access: .init(read: false, write: false))
            }
        }
    }
}
