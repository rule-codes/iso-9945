import Error
import Path

public final class LockedBox<T> {
    private var value: T
    // SAFETY: operating system threads block on this pair, which an actor cannot do; an atomic cannot put a thread to sleep.
    private let lock: ISO.`9945`.Kernel.Thread.Mutex

    public init(_ initial: T) {
        self.value = initial
        self.lock = .init()
    }

    public func withLock<R, E: Swift::Error>(_ body: (inout T) throws(E) -> R) throws(E) -> R {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }
}

extension LockedBox: @unchecked Sendable where T: Sendable {}

public final class Gate: @unchecked Sendable {
    // SAFETY: operating system threads block on this pair, which an actor cannot do; an atomic cannot put a thread to sleep.
    private let mutex: ISO.`9945`.Kernel.Thread.Mutex
    // SAFETY: operating system threads block on this pair, which an actor cannot do; an atomic cannot put a thread to sleep.
    private let condition: ISO.`9945`.Kernel.Thread.Condition
    private var isOpen: Bool

    public init() {
        self.mutex = .init()
        self.condition = .init()
        self.isOpen = false
    }

    @available(*, deprecated, message: "Write Gate(), then call open() if the gate starts open.")
    public convenience init(open: Bool) {
        self.init()
        if open { self.open() }
    }

    public func open() {
        mutex.lock()
        isOpen = true
        condition.broadcast()
        mutex.unlock()
    }

    public func wait() {
        mutex.lock()
        while !isOpen {
            condition.wait(mutex: mutex)
        }
        mutex.unlock()
    }
}

public final class Signal: @unchecked Sendable {
    // SAFETY: operating system threads block on this pair, which an actor cannot do; an atomic cannot put a thread to sleep.
    private let mutex: ISO.`9945`.Kernel.Thread.Mutex
    // SAFETY: operating system threads block on this pair, which an actor cannot do; an atomic cannot put a thread to sleep.
    private let condition: ISO.`9945`.Kernel.Thread.Condition
    private var signaled: Bool

    public init() {
        self.mutex = .init()
        self.condition = .init()
        self.signaled = false
    }

    public func signal() {
        mutex.lock()
        signaled = true
        condition.broadcast()
        mutex.unlock()
    }

    public func wait() {
        mutex.lock()
        while !signaled {
            condition.wait(mutex: mutex)
        }
        mutex.unlock()
    }
}
