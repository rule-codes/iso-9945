import Error
import ISO_9945_Kernel_Test_Support
import Synchronization
import Testing

#if canImport(Darwin)
    import Darwin
#elseif canImport(Glibc)
    import Glibc
#elseif canImport(Musl)
    import Musl
#endif

enum `ISO 9945.Kernel.Thread.Attributes Tests` {}

extension `ISO 9945.Kernel.Thread.Attributes Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

private func currentStackSize() -> Int {
    #if canImport(Darwin)
        return unsafe pthread_get_stacksize_np(pthread_self())
    #else
        typealias Attributes =
            @convention(c) (
                pthread_t, UnsafeMutablePointer<pthread_attr_t>
            ) -> Int32
        guard
            let process = unsafe dlopen(nil, RTLD_NOW),
            let symbol = unsafe dlsym(process, "pthread_getattr_np")
        else { return -1 }
        let attributes = withUnsafePointer(to: symbol) { address in
            unsafe address.withMemoryRebound(to: Attributes.self, capacity: 1) { unsafe $0.pointee }
        }
        var attr = pthread_attr_t()
        guard unsafe attributes(pthread_self(), &attr) == 0 else { return -1 }
        defer { _ = unsafe pthread_attr_destroy(&attr) }
        var size = 0
        guard unsafe pthread_attr_getstacksize(&attr, &size) == 0 else { return -1 }
        return size
    #endif
}

private func currentScheduling() -> (policy: Int32, priority: Int32) {
    var policy: Int32 = -1
    var parameter = sched_param()
    _ = unsafe pthread_getschedparam(pthread_self(), &policy, &parameter)
    return (policy, parameter.sched_priority)
}

extension `ISO 9945.Kernel.Thread.Attributes Tests`.Test.Unit {
    @Test
    func `stack size is the size the thread runs on`() throws {
        let requested = 4 << 20
        let observed = Atomic<Int>(0)
        let handle = try ISO.`9945`.Kernel.Thread.create(
            .init(stack: .init(size: Cardinal(UInt(requested))))
        ) {
            observed.store(currentStackSize(), ordering: .releasing)
        }
        try handle.join()
        #expect(observed.load(ordering: .acquiring) >= requested)
    }

    @Test
    func `scheduling policy and priority are the ones the thread runs with`() throws {
        let policy = ISO.`9945`.Kernel.Thread.Scheduling.Policy.other
        let priority = try #require(policy.priorities).lowerBound
        let observedPolicy = Atomic<Int32>(-1)
        let observedPriority = Atomic<Int32>(-1)
        let handle = try ISO.`9945`.Kernel.Thread.create(
            .init(scheduling: .init(policy: policy, priority: priority))
        ) {
            let current = currentScheduling()
            observedPolicy.store(current.policy, ordering: .releasing)
            observedPriority.store(current.priority, ordering: .releasing)
        }
        try handle.join()
        #expect(observedPolicy.load(ordering: .acquiring) == policy.rawValue)
        #expect(observedPriority.load(ordering: .acquiring) == priority)
    }

    @Test
    func `each policy has a range of priorities`() throws {
        for policy in [
            ISO.`9945`.Kernel.Thread.Scheduling.Policy.fifo,
            .roundRobin,
            .other,
        ] {
            let priorities = try #require(policy.priorities)
            #expect(priorities.lowerBound <= priorities.upperBound)
        }
    }

    @Test
    func `real-time policy runs or is refused with a typed error`() throws {
        let policy = ISO.`9945`.Kernel.Thread.Scheduling.Policy.fifo
        let priority = try #require(policy.priorities).lowerBound
        let ran = Atomic<Bool>(false)
        do throws(ISO.`9945`.Kernel.Thread.Error) {
            let handle = try ISO.`9945`.Kernel.Thread.create(
                .init(scheduling: .init(policy: policy, priority: priority))
            ) {
                ran.store(true, ordering: .releasing)
            }
            try handle.join()
            let didRun = ran.load(ordering: .acquiring)
            #expect(didRun)
        } catch {
            #expect(error == .create(.posix(EPERM)))
        }
    }
}

extension `ISO 9945.Kernel.Thread.Attributes Tests`.Test.`Edge Case` {
    @Test
    func `stack size below the minimum throws a stack error`() {
        #expect(throws: ISO.`9945`.Kernel.Thread.Error.stack(.posix(EINVAL))) {
            _ = try ISO.`9945`.Kernel.Thread.create(.init(stack: .init(size: 1))) {}
        }
    }

    @Test
    func `unknown policy throws a scheduling error`() {
        let policy = ISO.`9945`.Kernel.Thread.Scheduling.Policy(rawValue: 0x7fff)
        #expect(throws: ISO.`9945`.Kernel.Thread.Error.scheduling(.posix(EINVAL))) {
            _ = try ISO.`9945`.Kernel.Thread.create(
                .init(scheduling: .init(policy: policy, priority: 0))
            ) {}
        }
    }
}
