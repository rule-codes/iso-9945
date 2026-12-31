internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread {

    public final class Mutex: Sendable {
        let storage: Inline

        public init() {
            self.storage = Inline()
        }

        init(checked: Void) {
            self.storage = Inline(checked: ())
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Mutex {

    public func unlock() {
        storage.unlock()
    }

    public var lock: Lock { Lock(mutex: self) }

    public func withLock<T, E: Swift::Error>(_ body: () throws(E) -> T) throws(E) -> T {
        lock()
        defer { unlock() }
        return try body()
    }
}
