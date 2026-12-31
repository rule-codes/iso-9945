import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

enum `ISO.9945.Kernel.Thread.Condition Tests` {}

extension `ISO.9945.Kernel.Thread.Condition Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Thread.Condition Tests`.Test.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `init creates valid condition`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()
        _ = condition
    }

    @Test(.timeLimit(.minutes(1)))
    func `signal with no waiters is no-op`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()
        condition.signal()
    }

    @Test(.timeLimit(.minutes(1)))
    func `broadcast with no waiters is no-op`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()
        condition.broadcast()
    }

    @Test(.timeLimit(.minutes(1)))
    func `wait with timeout can return false`() {

        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        var sawTimeout = false
        let attempts = 10

        mutex.lock()
        for _ in 0..<attempts {
            let wasSignaled = condition.wait(mutex: mutex, timeout: .milliseconds(5))
            if !wasSignaled {
                sawTimeout = true
                break
            }

        }
        mutex.unlock()

        #expect(
            sawTimeout == true,
            "Should observe at least one timeout within \(attempts) attempts"
        )
    }

    @Test(.timeLimit(.minutes(1)))
    func `timed wait lasts at least its timeout`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()
        let clock = ContinuousClock()

        mutex.lock()
        var elapsed = Swift.Duration.zero
        for _ in 0..<10 {
            let start = clock.now
            let wasSignaled = condition.wait(mutex: mutex, timeout: .milliseconds(50))
            elapsed = clock.now - start
            if !wasSignaled { break }
        }
        mutex.unlock()

        #expect(elapsed >= .milliseconds(45))
        #expect(elapsed < .seconds(5))
    }

    @Test(.timeLimit(.minutes(1)))
    func `multiple conditions are independent`() {

        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition1 = ISO.`9945`.Kernel.Thread.Condition()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition2 = ISO.`9945`.Kernel.Thread.Condition()

        var sawTimeout1 = false
        var sawTimeout2 = false

        mutex.lock()
        for _ in 0..<10 {
            if !condition1.wait(mutex: mutex, timeout: .milliseconds(1)) {
                sawTimeout1 = true
                break
            }
        }
        for _ in 0..<10 {
            if !condition2.wait(mutex: mutex, timeout: .milliseconds(1)) {
                sawTimeout2 = true
                break
            }
        }
        mutex.unlock()

        #expect(sawTimeout1 == true)
        #expect(sawTimeout2 == true)
    }

    @Test(.timeLimit(.minutes(1)))
    func `signal and broadcast can be called repeatedly`() {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        for _ in 0..<100 {
            condition.signal()
            condition.broadcast()
        }
    }
}

extension `ISO.9945.Kernel.Thread.Condition Tests`.Test.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `signal wakes waiting thread`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        struct State {
            var phase: Phase = .initial
            var wokeWithoutTimeout = false

            enum Phase {
                case initial
                case aboutToWait
                case doneWaiting
            }
        }
        let harness = KernelThreadTest.Harness(State())

        let thread = try ISO.`9945`.Kernel.Thread.create {
            mutex.lock()

            harness.update { $0.phase = .aboutToWait }

            let woke = condition.wait(mutex: mutex, timeout: .seconds(5))

            harness.update {
                $0.wokeWithoutTimeout = woke
                $0.phase = .doneWaiting
            }

            mutex.unlock()
        }

        try harness.wait(until: { $0.phase == .aboutToWait })

        ISO.`9945`.Kernel.Thread.yield()

        mutex.lock()
        condition.signal()
        mutex.unlock()

        try harness.wait(until: { $0.phase == .doneWaiting })

        let result = harness.withLocked { $0.wokeWithoutTimeout }
        #expect(result == true, "Thread should have woken without timeout after signal")

        try thread.join()
    }

    @Test(.timeLimit(.minutes(1)))
    func `broadcast wakes all waiting threads`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()
        let threadCount = 3

        struct State {
            var threadsWaiting = 0
            var threadsWoken = 0
        }
        let harness = KernelThreadTest.Harness(State())

        for _ in 0..<threadCount {
            let thread = try ISO.`9945`.Kernel.Thread.create {
                mutex.lock()

                harness.update { $0.threadsWaiting += 1 }

                let woke = condition.wait(mutex: mutex, timeout: .seconds(5))

                if woke {
                    harness.update { $0.threadsWoken += 1 }
                }

                mutex.unlock()
            }
            try thread.detach()

        }

        try harness.wait(until: { $0.threadsWaiting >= threadCount })

        ISO.`9945`.Kernel.Thread.yield()

        mutex.lock()
        condition.broadcast()
        mutex.unlock()

        try harness.wait(until: { $0.threadsWoken >= threadCount })

        let woken = harness.withLocked { $0.threadsWoken }
        #expect(woken == threadCount, "All \(threadCount) threads should wake, got \(woken)")
    }

    @Test(.timeLimit(.minutes(1)))
    func `wait releases mutex while waiting`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        struct State {
            var phase: Phase = .initial

            enum Phase {
                case initial
                case isWaiting
                case doneWaiting
            }
        }
        let harness = KernelThreadTest.Harness(State())

        let waiterThread = try ISO.`9945`.Kernel.Thread.create {
            mutex.lock()
            harness.update { $0.phase = .isWaiting }
            _ = condition.wait(mutex: mutex, timeout: .seconds(5))

            harness.update { $0.phase = .doneWaiting }
            mutex.unlock()
        }

        try harness.wait(until: { $0.phase == .isWaiting })

        mutex.lock()
        let phase = harness.withLocked { $0.phase }
        #expect(phase == .isWaiting, "Mutex should be released while thread is waiting on condition")
        condition.signal()
        mutex.unlock()

        try harness.wait(until: { $0.phase == .doneWaiting })

        try waiterThread.join()
    }

    @Test(.timeLimit(.minutes(1)))
    func `wait reacquires mutex before returning`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        struct State {
            var phase: Phase = .initial
            var mainObservedHolding = false

            enum Phase {
                case initial
                case isWaiting
                case returnedAndHoldingMutex
                case acknowledged
                case released
            }
        }
        let harness = KernelThreadTest.Harness(State())

        let thread = try ISO.`9945`.Kernel.Thread.create {
            mutex.lock()
            harness.update { $0.phase = .isWaiting }

            _ = condition.wait(mutex: mutex, timeout: .seconds(5))

            harness.update { $0.phase = .returnedAndHoldingMutex }

            do {
                try harness.wait(until: { $0.phase == .acknowledged })
            } catch {

            }

            mutex.unlock()
            harness.update { $0.phase = .released }
        }

        try harness.wait(until: { $0.phase == .isWaiting })

        ISO.`9945`.Kernel.Thread.yield()

        mutex.lock()
        condition.signal()
        mutex.unlock()

        try harness.wait(until: { $0.phase == .returnedAndHoldingMutex })

        var mainCanAcquire = false
        do {
            try mutex.lock.immediate()
            mainCanAcquire = true
            mutex.unlock()
        } catch {
            mainCanAcquire = false
        }

        harness.update {
            $0.mainObservedHolding = !mainCanAcquire
            $0.phase = .acknowledged
        }

        try harness.wait(until: { $0.phase == .released })

        try thread.join()

        let observed = harness.withLocked { $0.mainObservedHolding }
        #expect(observed == true, "Thread should hold mutex immediately after wait returns")
    }

    @Test(.timeLimit(.minutes(1)))
    func `producer-consumer pattern works correctly`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()
        let itemCount = 100

        struct State {
            var buffer: [Int] = []
            var produced = 0
            var consumed = 0
            var producerDone = false
        }
        let harness = KernelThreadTest.Harness(State())

        let consumerThread = try ISO.`9945`.Kernel.Thread.create {
            for _ in 0..<itemCount {
                mutex.lock()

                while harness.withLocked({ $0.buffer.isEmpty && !$0.producerDone }) {
                    _ = condition.wait(mutex: mutex, timeout: .milliseconds(100))
                }

                let isEmpty = harness.withLocked { $0.buffer.isEmpty }
                if !isEmpty {
                    harness.update {
                        _ = $0.buffer.removeFirst()
                        $0.consumed += 1
                    }
                }

                mutex.unlock()
            }
        }

        let producerThread = try ISO.`9945`.Kernel.Thread.create {
            for i in (0..<itemCount) {
                mutex.lock()
                harness.update {
                    $0.buffer.append(i)
                    $0.produced += 1
                }
                condition.signal()
                mutex.unlock()

                ISO.`9945`.Kernel.Thread.yield()
            }

            mutex.lock()
            harness.update { $0.producerDone = true }
            condition.broadcast()
            mutex.unlock()
        }

        try producerThread.join()
        try consumerThread.join()

        let (produced, consumed) = harness.withLocked { ($0.produced, $0.consumed) }
        #expect(produced == itemCount, "Should produce \(itemCount) items, got \(produced)")
        #expect(consumed == itemCount, "Should consume \(itemCount) items, got \(consumed)")
    }
}

extension `ISO.9945.Kernel.Thread.Condition Tests`.Test.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `a wait on an inline mutex times out`() throws {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let mutex = ISO.`9945`.Kernel.Thread.Mutex.Inline.Checked()
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let condition = ISO.`9945`.Kernel.Thread.Condition()

        try mutex.lock()
        while condition.wait(mutex: mutex, timeout: .milliseconds(5)) {}
        try mutex.unlock()
    }

    @Test(.timeLimit(.minutes(1)))
    func `a signal wakes a thread that waits on an inline mutex`() throws {
        // SAFETY: `ready` is read and written only while `mutex` is held.
        final class Owner: @unchecked Sendable {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = ISO.`9945`.Kernel.Thread.Mutex.Inline()
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let condition = ISO.`9945`.Kernel.Thread.Condition()
            var ready = false
        }
        let owner = Owner()

        owner.mutex.lock()
        let thread = try ISO.`9945`.Kernel.Thread.create {
            owner.mutex.lock()
            owner.ready = true
            owner.condition.signal()
            owner.mutex.unlock()
        }
        while !owner.ready {
            owner.condition.wait(mutex: owner.mutex)
        }
        owner.mutex.unlock()

        try thread.join()
    }
}

extension `ISO.9945.Kernel.Thread.Condition Tests`.Test.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `a signal wakes a thread that waits on a checked inline mutex`() throws {
        // SAFETY: `ready` is read and written only while `mutex` is held.
        final class Owner: @unchecked Sendable {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = ISO.`9945`.Kernel.Thread.Mutex.Inline.Checked()
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let condition = ISO.`9945`.Kernel.Thread.Condition()
            var ready = false
        }
        let owner = Owner()

        try owner.mutex.lock()
        let thread = try ISO.`9945`.Kernel.Thread.create {
            do throws(ISO.`9945`.Kernel.Thread.Mutex.Lock.Error) {
                try owner.mutex.lock()
                owner.ready = true
                owner.condition.signal()
                try owner.mutex.unlock()
            } catch {
                preconditionFailure("the checked mutex refused: \(error)")
            }
        }
        while !owner.ready {
            owner.condition.wait(mutex: owner.mutex)
        }
        try owner.mutex.unlock()

        try thread.join()
    }
}
