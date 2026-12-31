import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

enum `ISO.9945.Kernel.Thread.Mutex Tests` {}

extension `ISO.9945.Kernel.Thread.Mutex Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Thread.Mutex Tests`.Test.Unit {
    @Test
    func `init creates valid mutex`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        _ = mutex
    }

    @Test
    func `lock and unlock complete successfully`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        mutex.lock()
        mutex.unlock()
    }

    @Test
    func `lock.immediate succeeds when available`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        try mutex.lock.immediate()
        mutex.unlock()
    }

    @Test
    func `lock.immediate and unlock cycle works repeatedly`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        let iterations = 100

        for _ in 0..<iterations {
            try mutex.lock.immediate()
            mutex.unlock()
        }
    }

    @Test
    func `withLock executes body`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        var executed = false

        mutex.withLock {
            executed = true
        }

        #expect(executed == true)
    }

    @Test
    func `withLock returns value from body`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()

        let result = mutex.withLock {
            return 42
        }

        #expect(result == 42)
    }

    @Test
    func `withLock releases mutex after body`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()

        mutex.withLock {}

        try mutex.lock.immediate()
        mutex.unlock()
    }

    @Test
    func `withLock releases mutex on throw`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()

        struct TestError: Swift::Error {}

        do {
            try mutex.withLock {
                throw TestError()
            }
        } catch is TestError {}

        try mutex.lock.immediate()
        mutex.unlock()
    }

    @Test
    func `multiple mutexes are independent`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex1 = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex2 = ISO.`9945`.Kernel.Thread.Mutex()

        mutex1.lock()
        try mutex2.lock.immediate()
        mutex2.unlock()
        mutex1.unlock()
    }

    @Test
    func `nested withLock on different mutexes`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex1 = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex2 = ISO.`9945`.Kernel.Thread.Mutex()
        var innerExecuted = false

        mutex1.withLock {
            mutex2.withLock {
                innerExecuted = true
            }
        }

        #expect(innerExecuted == true)
    }
}

extension `ISO.9945.Kernel.Thread.Mutex Tests`.Test.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `an inline mutex keeps a second thread out from lock until unlock`() throws {
        final class Owner: Sendable {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = ISO.`9945`.Kernel.Thread.Mutex.Inline()
        }
        let owner = Owner()

        struct State {
            var attempting = false
            var acquired = false
        }
        let harness = KernelThreadTest.Harness(State())

        owner.mutex.lock()

        let thread = try ISO.`9945`.Kernel.Thread.create {
            harness.update { $0.attempting = true }
            owner.mutex.lock()
            harness.update { $0.acquired = true }
            owner.mutex.unlock()
        }

        try harness.wait(until: { $0.attempting })
        #expect(harness.withLocked { $0.acquired } == false)

        owner.mutex.unlock()

        try harness.wait(until: { $0.acquired })
        try thread.join()
    }
}

extension `ISO.9945.Kernel.Thread.Mutex Tests`.Test.`Edge Case` {
    @Test
    func `a checked inline mutex refuses a second lock and an unlock while it is not held`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex.Inline.Checked()
        #expect { try mutex.unlock() } throws: { "\($0)" == "\(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error.platform(.posix(EPERM)))" }
        try mutex.lock()
        #expect { try mutex.lock() } throws: { "\($0)" == "\(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error.platform(.posix(EDEADLK)))" }
        try mutex.unlock()
    }

    @Test
    func `a checked mutex refuses a second lock from the same thread`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex.Checked()
        try mutex.lock()
        #expect { try mutex.lock() } throws: { "\($0)" == "\(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error.platform(.posix(EDEADLK)))" }
        try mutex.unlock()
    }

    @Test
    func `a checked mutex refuses an unlock while it is not held`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex.Checked()
        #expect { try mutex.unlock() } throws: { "\($0)" == "\(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error.platform(.posix(EPERM)))" }
        try mutex.lock()
        try mutex.unlock()
    }
}

extension `ISO.9945.Kernel.Thread.Mutex Tests`.Test.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `lock.immediate throws contention when held by another thread`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()

        struct State {
            var workerAttempting = false
            var lockImmediateThrew: Bool? = nil
            var workerDone = false
        }
        let harness = KernelThreadTest.Harness(State())

        mutex.lock()
        defer { mutex.unlock() }

        let thread = try ISO.`9945`.Kernel.Thread.create {
            harness.update { $0.workerAttempting = true }

            var didThrow = false
            do {
                try mutex.lock.immediate()
                mutex.unlock()
            } catch {
                didThrow = true
            }

            harness.update {
                $0.lockImmediateThrew = didThrow
                $0.workerDone = true
            }
        }

        try harness.wait(until: { $0.workerAttempting })
        try harness.wait(until: { $0.workerDone })

        let result = harness.withLocked { $0.lockImmediateThrew }
        #expect(
            result == true,
            "lock.immediate must throw when mutex is held by another thread"
        )

        try thread.join()
    }

    @Test(.timeLimit(.minutes(1)))
    func `lock blocks until mutex is available`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()

        struct State {
            var workerAttempting = false
            var workerAcquired = false
        }
        let harness = KernelThreadTest.Harness(State())

        mutex.lock()

        let thread = try ISO.`9945`.Kernel.Thread.create {
            harness.update { $0.workerAttempting = true }

            mutex.lock()
            harness.update { $0.workerAcquired = true }
            mutex.unlock()
        }

        try harness.wait(until: { $0.workerAttempting })

        #expect(
            harness.withLocked { $0.workerAcquired } == false,
            "Worker should be blocked waiting for mutex"
        )

        mutex.unlock()

        try harness.wait(until: { $0.workerAcquired })

        try thread.join()
    }

    @Test(.timeLimit(.minutes(1)))
    func `mutex protects shared counter from data races`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()

        struct State {
            var counter: Int = 0
            var threadsCompleted: Int = 0
        }
        let harness = KernelThreadTest.Harness(State())

        let iterations = 10_000
        let threadCount = 4

        for _ in 0..<threadCount {
            let thread = try ISO.`9945`.Kernel.Thread.create {
                for _ in 0..<iterations {
                    mutex.withLock {
                        harness.update { $0.counter += 1 }
                    }
                }

                harness.update { $0.threadsCompleted += 1 }
            }
            try thread.detach()

        }

        try harness.wait(until: { $0.threadsCompleted >= threadCount })

        let finalCount = harness.withLocked { $0.counter }
        #expect(
            finalCount == iterations * threadCount,
            "Counter should be exactly \(iterations * threadCount), got \(finalCount)"
        )
    }
}
