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

#if os(macOS) || os(Linux)

    extension `ISO.9945.Kernel.Thread.Mutex Tests`.Test.`Edge Case` {
        @Test(.timeLimit(.minutes(1)))
        func `error checking mutex reports a second lock from the same thread`() async {
            await #expect(processExitsWith: .failure) {
                // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
                let mutex = ISO.`9945`.Kernel.Thread.Mutex(kind: .errorChecking)
                mutex.lock()
                mutex.lock()
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `error checking mutex reports an unlock of a mutex not held`() async {
            await #expect(processExitsWith: .failure) {
                // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
                let mutex = ISO.`9945`.Kernel.Thread.Mutex(kind: .errorChecking)
                mutex.unlock()
            }
        }

        @Test
        func `error checking mutex locks and unlocks`() throws {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = ISO.`9945`.Kernel.Thread.Mutex(kind: .errorChecking)
            mutex.withLock {}
            try mutex.lock.immediate()
            mutex.unlock()
        }
    }

#endif

#if canImport(Darwin)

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

            final class Context: @unchecked Sendable {
                // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
                let mutex: ISO.`9945`.Kernel.Thread.Mutex
                let harness: KernelThreadTest.Harness<State>

                init(mutex: ISO.`9945`.Kernel.Thread.Mutex, harness: KernelThreadTest.Harness<State>) {
                    self.mutex = mutex
                    self.harness = harness
                }
            }
            let context = Context(mutex: mutex, harness: harness)

            mutex.lock()
            defer { mutex.unlock() }

            var thread: pthread_t? = nil
            let contextPtr = unsafe Unmanaged.passRetained(context).toOpaque()

            let rc = unsafe pthread_create(
                &thread,
                nil,
                { raw -> UnsafeMutableRawPointer? in
                    let ctx = unsafe Unmanaged<Context>.fromOpaque(raw).takeRetainedValue()

                    ctx.harness.update { $0.workerAttempting = true }

                    var didThrow = false
                    do {
                        try ctx.mutex.lock.immediate()
                        ctx.mutex.unlock()
                    } catch {
                        didThrow = true
                    }

                    ctx.harness.update {
                        $0.lockImmediateThrew = didThrow
                        $0.workerDone = true
                    }
                    return nil
                },
                unsafe contextPtr
            )

            #expect(rc == 0, "pthread_create should succeed")

            try harness.wait(until: { $0.workerAttempting })
            try harness.wait(until: { $0.workerDone })

            let result = harness.withLocked { $0.lockImmediateThrew }
            #expect(
                result == true,
                "lock.immediate must throw when mutex is held by another thread"
            )

            if let t = unsafe thread {
                unsafe pthread_join(t, nil)
            }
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

            final class Context: @unchecked Sendable {
                // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
                let mutex: ISO.`9945`.Kernel.Thread.Mutex
                let harness: KernelThreadTest.Harness<State>

                init(mutex: ISO.`9945`.Kernel.Thread.Mutex, harness: KernelThreadTest.Harness<State>) {
                    self.mutex = mutex
                    self.harness = harness
                }
            }
            let context = Context(mutex: mutex, harness: harness)

            mutex.lock()

            var thread: pthread_t? = nil
            let contextPtr = unsafe Unmanaged.passRetained(context).toOpaque()

            let rc = unsafe pthread_create(
                &thread,
                nil,
                { raw -> UnsafeMutableRawPointer? in
                    let ctx = unsafe Unmanaged<Context>.fromOpaque(raw).takeRetainedValue()

                    ctx.harness.update { $0.workerAttempting = true }

                    ctx.mutex.lock()
                    ctx.harness.update { $0.workerAcquired = true }
                    ctx.mutex.unlock()

                    return nil
                },
                unsafe contextPtr
            )

            #expect(rc == 0, "pthread_create should succeed")

            try harness.wait(until: { $0.workerAttempting })

            #expect(
                harness.withLocked { $0.workerAcquired } == false,
                "Worker should be blocked waiting for mutex"
            )

            mutex.unlock()

            try harness.wait(until: { $0.workerAcquired })

            if let t = unsafe thread {
                unsafe pthread_join(t, nil)
            }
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

            final class Context: @unchecked Sendable {
                // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
                let mutex: ISO.`9945`.Kernel.Thread.Mutex
                let harness: KernelThreadTest.Harness<State>
                let iterations: Int

                init(
                    mutex: ISO.`9945`.Kernel.Thread.Mutex,
                    harness: KernelThreadTest.Harness<State>,
                    iterations: Int
                ) {
                    self.mutex = mutex
                    self.harness = harness
                    self.iterations = iterations
                }
            }

            let iterations = 10_000
            let threadCount = 4
            let context = Context(mutex: mutex, harness: harness, iterations: iterations)

            var threads: [pthread_t?] = unsafe Array(repeating: nil, count: threadCount)

            for i in (0..<threadCount) {
                let contextPtr = unsafe Unmanaged.passRetained(context).toOpaque()
                let rc = unsafe pthread_create(
                    &threads[i],
                    nil,
                    { raw -> UnsafeMutableRawPointer? in
                        let ctx = unsafe Unmanaged<Context>.fromOpaque(raw).takeRetainedValue()

                        for _ in 0..<ctx.iterations {
                            ctx.mutex.withLock {
                                ctx.harness.update { $0.counter += 1 }
                            }
                        }

                        ctx.harness.update { $0.threadsCompleted += 1 }
                        return nil
                    },
                    unsafe contextPtr
                )

                #expect(rc == 0, "pthread_create should succeed for thread \(i)")
            }

            try harness.wait(until: { $0.threadsCompleted >= threadCount })

            for i in (0..<threadCount) {
                if let t = unsafe threads[i] {
                    unsafe pthread_join(t, nil)
                }
            }

            let finalCount = harness.withLocked { $0.counter }
            #expect(
                finalCount == iterations * threadCount,
                "Counter should be exactly \(iterations * threadCount), got \(finalCount)"
            )
        }
    }

#endif
