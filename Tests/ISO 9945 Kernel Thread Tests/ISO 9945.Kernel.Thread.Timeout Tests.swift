import ISO_9945_C_Library
import Standard_Library_Extensions_Test_Support
import Synchronization
import Testing

@testable import ISO_9945_Kernel_Thread

@Suite
struct `ISO 9945.Kernel.Thread.Timeout Tests` {
    @Test
    func `a duration keeps its whole nanoseconds`() {
        let interval = timespec.ISO_9945_Kernel_Thread::init(.seconds(3) + .nanoseconds(999_999_999))
        #expect(interval.tv_sec == 3)
        #expect(interval.tv_nsec == 999_999_999)
    }

    @Test
    func `the longest interval still counts in nanoseconds`() {
        #expect(timespec.ISO_9945_Kernel_Thread::init(.seconds(2) + .nanoseconds(3)).nanoseconds == 2_000_000_003)
        #expect(timespec.ISO_9945_Kernel_Thread::init(timespec.longest).nanoseconds == 8_589_934_592_000_000_000)
    }

    @Test
    func `a negative duration is over at once and one past every clock is cut off`() {
        #expect(timespec.ISO_9945_Kernel_Thread::init(.nanoseconds(-1)).tv_sec == 0)
        #expect(timespec.ISO_9945_Kernel_Thread::init(.nanoseconds(-1)).tv_nsec == 0)
        #expect(timespec.ISO_9945_Kernel_Thread::init(.seconds(Int64.max) * 4).tv_sec == 1 << 33)
    }

    @Test
    func `a deadline carries full seconds and stops at the last second`() {
        var deadline = timespec()
        deadline.tv_sec = 1
        deadline.tv_nsec = 999_999_999
        deadline.advance(by: timespec.ISO_9945_Kernel_Thread::init(.nanoseconds(1)))
        #expect(deadline.tv_sec == 2)
        #expect(deadline.tv_nsec == 0)

        deadline.advance(by: timespec.ISO_9945_Kernel_Thread::init(.nanoseconds(999_999_999)))
        #expect(deadline.tv_sec == 2)
        #expect(deadline.tv_nsec == 999_999_999)

        deadline.tv_sec = .max
        deadline.advance(by: timespec.ISO_9945_Kernel_Thread::init(.nanoseconds(1)))
        #expect(deadline.tv_sec == .max)
        deadline.advance(by: timespec.ISO_9945_Kernel_Thread::init(.seconds(1)))
        #expect(deadline.tv_sec == .max)
    }

    @Test(.hang, arguments: [Swift.Duration.seconds(Int64.max), .seconds(Int64.max) * 4])
    func `a wait without a reachable end lasts until the signal`(timeout: Swift.Duration) throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        mutex.lock()
        let thread = try ISO.`9945`.Kernel.Thread.create {
            mutex.withLock { condition.signal() }
        }
        #expect(condition.wait(mutex: mutex, timeout: timeout))
        mutex.unlock()
        try thread.join()
    }

    @Test(.hang)
    func `a wait on a checked mutex releases it and takes it back`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex.Checked()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        try mutex.lock()
        #expect(!condition.wait(mutex: mutex, timeout: .seconds(-1)))
        for isTimed in [false, true] {
            let hasRun = Atomic<Bool>(false)
            let thread = try ISO.`9945`.Kernel.Thread.create {
                do throws(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error) {
                    try mutex.lock()
                    hasRun.store(true, ordering: .releasing)
                    condition.signal()
                    try mutex.unlock()
                } catch {
                    Issue.record(error)
                }
            }
            while !hasRun.load(ordering: .acquiring) {
                if isTimed {
                    #expect(condition.wait(mutex: mutex, timeout: .seconds(Int64.max)))
                } else {
                    condition.wait(mutex: mutex)
                }
            }
            try mutex.unlock()
            try thread.join()
            try mutex.lock()
        }
        try mutex.unlock()
    }

    @Test(.bug("https://github.com/rule-codes/Issues/issues/433"))
    func `a sleep of no length returns at once`() {
        #expect(ISO.`9945`.Kernel.Thread.sleep(.zero) == nil)
        #expect(ISO.`9945`.Kernel.Thread.sleep(.seconds(Int64.min)) == nil)
    }
}
