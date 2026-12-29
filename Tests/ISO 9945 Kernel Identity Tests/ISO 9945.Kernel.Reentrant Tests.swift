import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

@testable import ISO_9945_Kernel_Identity

@Suite
struct `ISO 9945.Kernel.Reentrant Tests` {

    typealias Reentrant = ISO.`9945`.Kernel.Reentrant

    @Test
    func `a buffer that is too small doubles until the call fits`() throws {
        var counts: [Int] = []
        let value = try unsafe Reentrant.call(capacity: 3) { _, count in
            counts.append(count)
            return count < 20 ? (ERANGE, nil) : (0, count)
        }

        #expect(value == 24)
        #expect(counts == [3, 6, 12, 24])
    }

    @Test
    func `the buffer stops growing at the limit`() {
        var counts: [Int] = []

        #expect(throws: Error::Error(code: .posix(ERANGE))) {
            _ = try unsafe Reentrant.call(capacity: 4, limit: 16) { _, count -> (code: Int32, value: Int?) in
                counts.append(count)
                return (ERANGE, nil)
            }
        }
        #expect(counts == [4, 8, 16])
    }

    @Test
    func `any other error ends the call at once`() {
        var calls = 0

        #expect(throws: Error::Error(code: .posix(EIO))) {
            _ = try unsafe Reentrant.call(capacity: 4) { _, _ -> (code: Int32, value: Int?) in
                calls += 1
                return (EIO, nil)
            }
        }
        #expect(calls == 1)
    }

    @Test(arguments: [Int.min, -1, 0])
    func `a capacity below one starts at one`(capacity: Int) throws {
        let value = try unsafe Reentrant.call(capacity: capacity) { _, count in (0, count) }

        #expect(value == 1)
    }

    @Test
    func `the buffer starts zeroed`() throws {
        let clean = try unsafe Reentrant.call(capacity: 512) { buffer, count in
            unsafe (0, UnsafeBufferPointer(start: buffer, count: count).allSatisfy { $0 == 0 })
        }

        #expect(clean == true)
    }
}
