import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

@testable import ISO_9945_Kernel_Memory

@Suite(.enabled(if: unsafe getenv("GITHUB_ACTIONS") != nil))
struct `ISO 9945.Kernel.Memory.Lock Tests` {
    @Test
    func `a mapped page is locked and unlocked`() throws {
        let pageSize = Memory.Address.Count(Memory.Page.size.underlying.rawValue)
        let region = try Memory.Map.Anonymous.map(length: pageSize)
        defer { try? Memory.Map.unmap(region) }
        let address = unsafe UnsafeRawPointer(bitPattern: region.base.bitPattern)!

        #expect(throws: Never.self) {
            try unsafe Memory.Lock.lock(address: address, length: pageSize)
            try unsafe Memory.Lock.unlock(address: address, length: pageSize)
        }
    }

    @Test
    func `locking all of nothing is refused`() {
        #expect(throws: Memory.Lock.Error.self) { try Memory.Lock.lockAll(flags: 0) }
        #expect(throws: Memory.Lock.Error.self) { try Memory.Lock.lockAll(.init(rawValue: 0)) }
    }

    @Test
    func `unlocking all succeeds or names itself`() {
        do throws(Memory.Lock.Error) {
            try Memory.Lock.unlockAll()
        } catch {
            guard case .unlockAll = error else {
                Issue.record("\(error)")
                return
            }
        }
    }
}
