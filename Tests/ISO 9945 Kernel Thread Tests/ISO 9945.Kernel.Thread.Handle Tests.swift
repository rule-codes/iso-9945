import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

enum `ISO.9945.Kernel.Thread.Handle Tests` {}

extension `ISO.9945.Kernel.Thread.Handle Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Thread.Handle Tests`.Test.Unit {
    @Test
    func `a relinquished thread is another than the caller and is joined by its identity`() throws {
        let handle = try ISO.`9945`.Kernel.Thread.create {}
        let identity = handle.relinquish()
        #expect(identity != .current)
        #expect(identity == ISO.`9945`.Kernel.Thread.Handle.Identity(bitPattern: identity.bitPattern))
        try unsafe identity.join()
    }

    @Test
    func `a handle equals itself with the same hash, and no other thread's`() throws {
        let first = try ISO.`9945`.Kernel.Thread.create {}
        let second = try ISO.`9945`.Kernel.Thread.create {}
        let itself = first == first
        let other = first == second
        let hashes = first.hashValue == first.hashValue
        try first.join()
        try second.join()
        #expect(itself)
        #expect(!other)
        #expect(hashes)
    }

    @Test
    func `the identity zero names no thread to join`() {
        let none = ISO.`9945`.Kernel.Thread.Handle.Identity(bitPattern: 0)
        #expect(throws: ISO.`9945`.Kernel.Thread.Error.join(.ESRCH)) { try unsafe none.join() }
    }

    @Test
    func `a thread that joins itself is refused`() async throws {
        let (answers, answer) = AsyncStream.makeStream(of: Void.self)
        let handle = try ISO.`9945`.Kernel.Thread.create {
            #expect(throws: ISO.`9945`.Kernel.Thread.Error.join(.EDEADLK)) {
                try unsafe ISO.`9945`.Kernel.Thread.Handle.Identity.current.join()
            }
            answer.finish()
        }
        for await _ in answers {}
        try handle.join()
    }

    @Test
    func `the current identity equals itself`() {
        #expect(ISO.`9945`.Kernel.Thread.Handle.Identity.current == .current)
    }
}
