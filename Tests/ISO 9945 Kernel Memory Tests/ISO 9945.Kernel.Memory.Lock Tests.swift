import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@testable import ISO_9945_Kernel_Memory

@Suite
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
    func `a range past the address space is refused`() {
        let address = unsafe UnsafeRawPointer(bitPattern: 1 << 40)!
        let length = Memory.Address.Count(UInt(1) << 62)

        #expect(throws: Memory.Lock.Error.self) { try unsafe Memory.Lock.lock(address: address, length: length) }
        #expect(throws: Memory.Lock.Error.self) { try unsafe Memory.Lock.unlock(address: address, length: length) }
    }

    #if os(Linux)
        @Test(.hang)
        func `all pages are locked, or refused past the limit, and unlocked`() async {
            await #expect(processExitsWith: .success) {
                do throws(Memory.Lock.Error) {
                    try Memory.Lock.lockAll(.current)
                } catch {
                    #expect(error == .lockAll(.posix(ENOMEM)) || error == .lockAll(.posix(EPERM)))
                }
                #expect(throws: Never.self) { try Memory.Lock.unlockAll() }
                let file = unsafe try #require(fopen("/proc/self/status", "r"))
                var line = [CChar](repeating: 0, count: 4096)
                var locked: [Swift::String] = []
                while unsafe fgets(&line, 4096, file) != nil {
                    let text = Swift::String(decoding: line.prefix { $0 != 0 }.map(UInt8.init(bitPattern:)), as: UTF8.self)
                    if text.hasPrefix("VmLck:") { locked = text.split(whereSeparator: \.isWhitespace).map(Swift::String.init) }
                }
                unsafe fclose(file)
                #expect(locked == ["VmLck:", "0", "kB"])
            }
        }
    #endif

    @Test
    func `only a result of zero is no error`() {
        #expect(throws: Never.self) { try Memory.Lock.check(0, Memory.Lock.Error.unlockAll) }
        #expect(throws: Memory.Lock.Error.unlockAll(.posix(EPERM))) {
            errno = EPERM
            try Memory.Lock.check(-1, Memory.Lock.Error.unlockAll)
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
