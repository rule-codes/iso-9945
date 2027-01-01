#if os(Linux)
    import Error
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    import Synchronization
    import Standard_Library_Extensions_Test_Support
    import Testing

    @testable import ISO_9945_Kernel_Thread

    private typealias Thread = ISO.`9945`.Kernel.Thread

    @Suite
    struct `ISO 9945.Kernel.Thread.Failure Tests` {
        @Test
        func `every error names what failed`() {
            let code = Error::Error.Code.posix(EINVAL)
            let suffix = Swift::String(describing: code)
            #expect(Thread.Error.create(code).description == "Thread creation failed: " + suffix)
            #expect(Thread.Error.attributes(code).description == "Thread attributes could not be initialized: " + suffix)
            #expect(Thread.Error.stack(code).description == "Thread stack size was refused: " + suffix)
            #expect(Thread.Error.scheduling(code).description == "Thread scheduling attributes were refused: " + suffix)
            #expect(Thread.Error.join(code).description == "Thread join failed: " + suffix)
            #expect(Thread.Error.detach(code).description == "Thread detach failed: " + suffix)
            #expect(Thread.Error.keyCreate(code).description == "Thread-local storage key creation failed: " + suffix)
            #expect(Thread.Error.keySet(code).description == "Thread-local storage slot write failed: " + suffix)
        }

        @Test
        func `a thread cannot join itself`() throws {
            let harness = KernelThreadTest.Harness<Thread.Error?>(nil)
            let handle = try Thread.create {
                do throws(Thread.Error) {
                    try Thread.Handle(rawValue: pthread_self()).join()
                } catch {
                    harness.update { $0 = error }
                }
            }
            try harness.wait(until: { $0 == .join(.posix(EDEADLK)) })
            try handle.join()
        }

        @Test
        func `a thread is detached once`() throws {
            let harness = KernelThreadTest.Harness<Thread.Error?>(nil)
            _ = try Thread.create {
                do throws(Thread.Error) {
                    try Thread.Handle(rawValue: pthread_self()).detach()
                    try Thread.Handle(rawValue: pthread_self()).detach()
                } catch {
                    harness.update { $0 = error }
                }
            }
            try harness.wait(until: { $0 == .detach(.posix(EINVAL)) })
        }

        @Test
        func `a thread that is current says so`() throws {
            let isCurrent = Atomic<Bool>(false)
            let handle = try Thread.create {
                isCurrent.store(Thread.Handle(rawValue: pthread_self()).isCurrent, ordering: .releasing)
            }
            try handle.join()
            let answer = isCurrent.load(ordering: .acquiring)
            #expect(answer)
        }

        @Test
        func `a priority outside its policy is refused`() {
            #expect(throws: Thread.Error.scheduling(.posix(EINVAL))) {
                _ = try Thread.create(.init(scheduling: .init(policy: .other, priority: 99))) {}
            }
        }

        @Test
        func `a stack larger than the address space starts no thread and frees its body`() {
            final class Token: Sendable {}
            weak var left: Token?
            do {
                let token = Token()
                left = token
                #expect(throws: Thread.Error.create(.posix(EAGAIN))) {
                    _ = try Thread.create(.init(stack: .init(size: 1_152_921_504_606_846_976))) { _ = token }
                }
            }
            #expect(left == nil)
        }

        @Test
        func `an unknown policy has no priorities`() {
            #expect(Thread.Scheduling.Policy(rawValue: 0x7fff).priorities == nil)
        }

        @Test
        func `keys run out with an error, with and without a destructor`() async {
            await #expect(processExitsWith: .success) {
                var keys: [Thread.Key] = []
                #expect(throws: Thread.Error.keyCreate(.posix(EAGAIN))) {
                    while keys.count <= 1 << 16 { keys.append(try Thread.Key()) }
                }
                #expect(throws: Thread.Error.keyCreate(.posix(EAGAIN))) {
                    _ = try unsafe Thread.Key(destructor: { _ in })
                }
                #expect(!keys.isEmpty)
            }
        }

        @Test
        func `a key that is gone leaves its place to the next`() throws {
            for _ in 0..<2 * Int(PTHREAD_KEYS_MAX) { _ = try Thread.Key() }
        }

        @Test
        func `an immediate lock of a mutex that is held reports contention`() throws {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Thread.Mutex()
            mutex.lock()
            #expect { try mutex.lock.immediate() } throws: {
                if case Thread.Mutex.Lock.Error.contention = $0 { true } else { false }
            }
            mutex.unlock()
        }

        @Test
        func `a body under withLock runs while the mutex is held`() throws {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Thread.Mutex()
            mutex.withLock {
                _ = #expect(throws: Thread.Mutex.Lock.Error.self) { try mutex.lock.immediate() }
            }
            try mutex.lock.immediate()
            mutex.unlock()
        }

        @Test(.hang, .bug("https://github.com/rule-codes/Issues/issues/433"))
        func `a sleep cut short by a signal gives back what was left`() async {
            await #expect(processExitsWith: .success) {
                _ = try ISO.`9945`.Kernel.Signal.Mask.change(.unblock, signals: ISO.`9945`.Kernel.Signal.Set(.user1))
                _ = unsafe try ISO.`9945`.Kernel.Signal.Action.set(signal: .user1, .init(handler: .custom { _ in }))
                let sleeper = pthread_self()
                let isAwake = Atomic<Bool>(false)
                let waker = try Thread.create {
                    while !isAwake.load(ordering: .acquiring) {
                        pthread_kill(sleeper, SIGUSR1)
                        Thread.yield()
                    }
                }
                let left = Thread.sleep(.seconds(1000))
                let longest = Swift.Duration.seconds(Int64.max) * 18
                let leftOfLongest = Thread.sleep(longest)
                isAwake.store(true, ordering: .releasing)
                try waker.join()
                let remaining = try #require(left)
                #expect(remaining > .seconds(900))
                #expect(remaining <= .seconds(1000))
                let remainingOfLongest = try #require(leftOfLongest)
                #expect(remainingOfLongest > longest - .seconds(100))
                #expect(remainingOfLongest <= longest)
            }
        }
    }
#endif
