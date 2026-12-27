#if Lock
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Lock {

        public struct Token: ~Copyable, Sendable {

            @usableFromInline internal let descriptor: ISO.`9945`.Kernel.Descriptor
            @usableFromInline internal let range: ISO.`9945`.Kernel.Lock.Range
            @usableFromInline internal var isReleased: Bool

            public init(
                descriptor: consuming ISO.`9945`.Kernel.Descriptor,
                range: ISO.`9945`.Kernel.Lock.Range = .file,
                kind: ISO.`9945`.Kernel.Lock.Kind,
                acquire: ISO.`9945`.Kernel.Lock.Acquire = .wait
            ) throws(ISO.`9945`.Kernel.Lock.Error) {

                try Self.acquireLock(
                    descriptor: descriptor,
                    range: range,
                    kind: kind,
                    acquire: acquire
                )

                self.descriptor = descriptor
                self.range = range
                self.isReleased = false
            }

            deinit {

                guard !isReleased else { return }
                do throws(ISO.`9945`.Kernel.Lock.Error) {
                    try ISO.`9945`.Kernel.Lock.unlock(descriptor, range: range)
                } catch {}
            }
        }
    }

    extension ISO.`9945`.Kernel.Lock.Token {

        public mutating func release() throws(ISO.`9945`.Kernel.Lock.Error) {
            guard !isReleased else { return }
            try ISO.`9945`.Kernel.Lock.unlock(descriptor, range: range)
            isReleased = true
        }
    }

    extension ISO.`9945`.Kernel.Lock.Token {

        private static func acquireLock(
            descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            range: ISO.`9945`.Kernel.Lock.Range,
            kind: ISO.`9945`.Kernel.Lock.Kind,
            acquire: ISO.`9945`.Kernel.Lock.Acquire
        ) throws(ISO.`9945`.Kernel.Lock.Error) {
            switch acquire {
            case .try:
                try ISO.`9945`.Kernel.Lock.Immediate.lock(descriptor, range: range, kind: kind)

            case .wait:
                try ISO.`9945`.Kernel.Lock.lock(descriptor, range: range, kind: kind)

            case .deadline(let deadline):
                try acquireWithDeadline(
                    descriptor: descriptor,
                    range: range,
                    kind: kind,
                    deadline: deadline
                )
            }
        }

        private static func acquireWithDeadline(
            descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            range: ISO.`9945`.Kernel.Lock.Range,
            kind: ISO.`9945`.Kernel.Lock.Kind,
            deadline: Clock.Monotonic.Instant
        ) throws(ISO.`9945`.Kernel.Lock.Error) {
            var backoff = 1
            var now = Clock.Monotonic.now
            while now < deadline {
                do throws(ISO.`9945`.Kernel.Lock.Error) {
                    return try ISO.`9945`.Kernel.Lock.Immediate.lock(descriptor, range: range, kind: kind)
                } catch {
                    guard case .contention = error else { throw error }
                }
                sleep(min(.milliseconds(backoff), deadline.offset - now.offset))
                backoff = min(backoff * 2, 100)
                now = Clock.Monotonic.now
            }
            throw .timedOut
        }

        private static func sleep(_ duration: Swift.Duration) {
            let (seconds, attoseconds) = duration.components

            var ts = timespec()
            ts.tv_sec = Int(clamping: seconds)
            ts.tv_nsec = Int(truncatingIfNeeded: attoseconds / 1_000_000_000)
            unsafe nanosleep(&ts, nil)
        }
    }

    extension ISO.`9945`.Kernel.Lock {
        public static func withExclusive<T, E: Swift::Error>(
            _ descriptor: consuming ISO.`9945`.Kernel.Descriptor,
            range: ISO.`9945`.Kernel.Lock.Range = .file,
            acquire: ISO.`9945`.Kernel.Lock.Acquire = .wait,
            _ body: () throws(E) -> T
        ) throws(ISO.`9945`.Kernel.Lock.Scope.Error<E>) -> T {
            try with(.exclusive, on: descriptor, range: range, acquire: acquire, body)
        }

        public static func withShared<T, E: Swift::Error>(
            _ descriptor: consuming ISO.`9945`.Kernel.Descriptor,
            range: ISO.`9945`.Kernel.Lock.Range = .file,
            acquire: ISO.`9945`.Kernel.Lock.Acquire = .wait,
            _ body: () throws(E) -> T
        ) throws(ISO.`9945`.Kernel.Lock.Scope.Error<E>) -> T {
            try with(.shared, on: descriptor, range: range, acquire: acquire, body)
        }

        private static func with<T, E: Swift::Error>(
            _ kind: ISO.`9945`.Kernel.Lock.Kind,
            on descriptor: consuming ISO.`9945`.Kernel.Descriptor,
            range: ISO.`9945`.Kernel.Lock.Range,
            acquire: ISO.`9945`.Kernel.Lock.Acquire,
            _ body: () throws(E) -> T
        ) throws(ISO.`9945`.Kernel.Lock.Scope.Error<E>) -> T {
            let token: Token
            do throws(ISO.`9945`.Kernel.Lock.Error) {
                token = try Token(descriptor: consume descriptor, range: range, kind: kind, acquire: acquire)
            } catch {
                throw .lock(error)
            }
            do throws(E) {
                let result = try body()
                _ = consume token
                return result
            } catch {
                throw .body(error)
            }
        }
    }
#endif
