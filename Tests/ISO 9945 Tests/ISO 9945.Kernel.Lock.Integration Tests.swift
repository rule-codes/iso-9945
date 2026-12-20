#if Environment && File && Lock
    import Error
    @_spi(Syscall) import ISO_9945_Kernel_Lock
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #endif

    private enum LockTestHelper {

        static func executablePath() -> Swift::String? {
            TestExecutable.path("iso-9945-lock-helper", overrides: ["ISO_9945_LOCK_HELPER"])
        }

        static func spawn(
            lockingFile filePath: Swift::String,
            forMilliseconds milliseconds: Int
        ) throws(TestExecutable.Failure) -> ISO.`9945`.Kernel.Process.ID {
            guard let helperPath = executablePath() else {
                throw .notFound(TestExecutable.NotFound(name: "iso-9945-lock-helper"))
            }
            let allArgs = [helperPath, filePath, "\(milliseconds)"]
            let envp: [Swift::String] = []

            do throws(Path.String.Error<ISO.`9945`.Kernel.Process.Error>) {
                return try unsafe Path.scope.array(allArgs, envp) {
                    (
                        argvPtr: UnsafePointer<UnsafePointer<Path.Char>?>,
                        envpPtr: UnsafePointer<UnsafePointer<Path.Char>?>
                    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in
                    try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                        path: argvPtr[0]!,
                        argv: argvPtr,
                        envp: envpPtr
                    )
                }
            } catch {
                throw .spawn(error)
            }
        }

        static func waitForContention(
            on fd: borrowing ISO.`9945`.Kernel.Descriptor,
            timeout: Swift.Duration = .milliseconds(2000)
        ) -> Bool {
            let deadline = Clock.Continuous.Instant(offset: Clock.Continuous.now.offset + timeout)
            while Clock.Continuous.now < deadline {
                do {

                    try ISO.`9945`.Kernel.Lock.Immediate.lock(
                        fd: fd._rawValue,
                        range: .file,
                        kind: .exclusive
                    )

                    do {
                        try ISO.`9945`.Kernel.Lock.unlock(fd: fd._rawValue, range: .file)
                    } catch {
                    }

                    _ = ISO.`9945`.Kernel.Thread.sleep(.milliseconds(5))
                } catch {

                    return true
                }
            }
            return false
        }
    }

    private func makeLockTestFile(prefix: Swift::String) throws(Path.String.Error<ISO.`9945`.Kernel.File.Open.Error>) -> Swift::String {
        let path = KernelIOTest.makeTempPath(prefix: prefix)
        let fd = try KernelIOTest.open(at: path)
        KernelIOTest.write(Swift::String(repeating: "x", count: 1024), to: fd)
        return path
    }

    private func openLockTestFile(
        _ path: Swift::String
    ) throws(Path.String.Error<ISO.`9945`.Kernel.File.Open.Error>) -> ISO.`9945`.Kernel.Descriptor {
        try Path.scope(path) {
            (p: borrowing Path.Borrowed) throws(ISO.`9945`.Kernel.File.Open.Error) -> ISO.`9945`.Kernel.Descriptor in
            try ISO.`9945`.Kernel.File.Open.open(
                path: p,
                mode: .readWrite,
                permissions: .ownerReadWrite,
                options: []
            )
        }
    }

    enum `ISO 9945.Kernel.Lock.Integration Tests` {}

    extension `ISO 9945.Kernel.Lock.Integration Tests` {
        @Suite
        struct `POSIX Lock Integration` {}
    }

    extension `ISO 9945.Kernel.Lock.Integration Tests`.`POSIX Lock Integration` {
        @Test
        func `Token acquires and releases lock`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-token")
            defer { KernelIOTest.cleanup(path: path) }

            var token = try ISO.`9945`.Kernel.Lock.Token(
                descriptor: try openLockTestFile(path),
                range: .file,
                kind: .exclusive,
                acquire: .wait
            )

            try token.release()
        }

        @Test
        func `Try lock returns immediately when uncontested`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-try")
            defer { KernelIOTest.cleanup(path: path) }

            var token = try ISO.`9945`.Kernel.Lock.Token(
                descriptor: try openLockTestFile(path),
                range: .file,
                kind: .exclusive,
                acquire: .try
            )

            try token.release()
        }

        @Test
        func `Shared lock can be acquired`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-shared")
            defer { KernelIOTest.cleanup(path: path) }

            var token = try ISO.`9945`.Kernel.Lock.Token(
                descriptor: try openLockTestFile(path),
                range: .file,
                kind: .shared,
                acquire: .wait
            )

            try token.release()
        }

        @Test
        func `Byte-range lock on specific range`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-range")
            defer { KernelIOTest.cleanup(path: path) }

            var token = try ISO.`9945`.Kernel.Lock.Token(
                descriptor: try openLockTestFile(path),
                range: .bytes(
                    start: ISO.`9945`.Kernel.File.Offset(100),
                    end: ISO.`9945`.Kernel.File.Offset(200)
                ),
                kind: .exclusive,
                acquire: .wait
            )

            try token.release()
        }

        @Test(.timeLimit(.minutes(1)))
        func `Lock with deadline times out when contested by another process`() throws {

            let pathString = try makeLockTestFile(prefix: "posix-lock-deadline")
            defer { KernelIOTest.cleanup(path: pathString) }

            let helper = try LockTestHelper.spawn(
                lockingFile: pathString,
                forMilliseconds: 1000
            )

            let contentFd = try openLockTestFile(pathString)
            let detected = LockTestHelper.waitForContention(on: contentFd, timeout: .milliseconds(2000))
            #expect(detected, "Helper should have acquired the lock")

            let deadline = Clock.Continuous.Instant(offset: Clock.Continuous.now.offset + .milliseconds(100))
            #expect(throws: ISO.`9945`.Kernel.Lock.Error.self) {
                _ = try ISO.`9945`.Kernel.Lock.Token(
                    descriptor: try openLockTestFile(pathString),
                    range: .file,
                    kind: .exclusive,
                    acquire: .deadline(deadline)
                )
            }

            do {
                _ = try ISO.`9945`.Kernel.Process.Wait.wait(.process(helper))
            } catch {
            }
        }
    }

    extension `ISO 9945.Kernel.Lock.Integration Tests`.`POSIX Lock Integration` {
        @Test
        func `Direct lock and unlock API`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-direct")
            defer { KernelIOTest.cleanup(path: path) }

            let fd = try openLockTestFile(path)

            try ISO.`9945`.Kernel.Lock.lock(fd: fd._rawValue, range: .file, kind: .exclusive)

            try ISO.`9945`.Kernel.Lock.unlock(fd: fd._rawValue, range: .file)
        }

        @Test
        func `Immediate lock succeeds when uncontested`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-immediate")
            defer { KernelIOTest.cleanup(path: path) }

            let fd = try openLockTestFile(path)

            try ISO.`9945`.Kernel.Lock.Immediate.lock(fd: fd._rawValue, range: .file, kind: .exclusive)

            try ISO.`9945`.Kernel.Lock.unlock(fd: fd._rawValue, range: .file)
        }

    }

    extension `ISO 9945.Kernel.Lock.Integration Tests`.`POSIX Lock Integration` {
        @Test
        func `withExclusive executes body under lock`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-with")
            defer { KernelIOTest.cleanup(path: path) }

            var executed = false

            try ISO.`9945`.Kernel.Lock.withExclusive(try openLockTestFile(path)) {
                executed = true
            }

            #expect(executed == true)
        }

        @Test
        func `withShared allows concurrent reads`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-with-shared")
            defer { KernelIOTest.cleanup(path: path) }

            var executed = false

            try ISO.`9945`.Kernel.Lock.withShared(try openLockTestFile(path)) {
                executed = true
            }

            #expect(executed == true)
        }

        @Test
        func `withExclusive returns value from body`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-with-return")
            defer { KernelIOTest.cleanup(path: path) }

            let result = try ISO.`9945`.Kernel.Lock.withExclusive(try openLockTestFile(path)) {
                42
            }

            #expect(result == 42)
        }
    }

    extension `ISO 9945.Kernel.Lock.Integration Tests`.`POSIX Lock Integration` {
        @Test(.timeLimit(.minutes(1)))
        func `release allows cross-process acquisition`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-release-verify")
            defer { KernelIOTest.cleanup(path: path) }

            let fd = try openLockTestFile(path)
            try ISO.`9945`.Kernel.Lock.lock(fd: fd._rawValue, range: .file, kind: .exclusive)

            let helper = try LockTestHelper.spawn(lockingFile: path, forMilliseconds: 100)

            _ = ISO.`9945`.Kernel.Thread.sleep(.milliseconds(50))

            try ISO.`9945`.Kernel.Lock.unlock(fd: fd._rawValue, range: .file)

            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(helper))
            let exitedCleanly = result?.status.classification == .exited(code: 0)
            #expect(exitedCleanly, "Helper should exit cleanly after acquiring released lock")
        }

        @Test(.timeLimit(.minutes(1)))
        func `withExclusive releases lock visible to other process`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-with-release-verify")
            defer { KernelIOTest.cleanup(path: path) }

            try ISO.`9945`.Kernel.Lock.withExclusive(try openLockTestFile(path)) {

            }

            let helper = try LockTestHelper.spawn(lockingFile: path, forMilliseconds: 50)
            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(helper))
            let exitedCleanly = result?.status.classification == .exited(code: 0)
            #expect(exitedCleanly, "Helper should acquire lock after withExclusive released it")
        }

        @Test(.timeLimit(.minutes(1)))
        func `Token release allows cross-process acquisition`() throws {
            let path = try makeLockTestFile(prefix: "posix-lock-token-release-verify")
            defer { KernelIOTest.cleanup(path: path) }

            var token = try ISO.`9945`.Kernel.Lock.Token(
                descriptor: try openLockTestFile(path),
                range: .file,
                kind: .exclusive,
                acquire: .wait
            )

            try token.release()

            let helper = try LockTestHelper.spawn(lockingFile: path, forMilliseconds: 50)
            let result = try ISO.`9945`.Kernel.Process.Wait.wait(.process(helper))
            let exitedCleanly = result?.status.classification == .exited(code: 0)
            #expect(exitedCleanly, "Helper should acquire lock after Token.release()")
        }
    }
#endif
