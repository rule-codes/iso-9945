#if os(macOS) || os(Linux)

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #endif

    import Testing

    import Path
    import Error
    import ISO_9945
    import ISO_9945_Kernel_Process
    import ISO_9945_Kernel_File

    public enum POSIXTestHelper {

        public static func executablePath() -> Swift::String? {
            TestExecutable.path(
                "iso-9945-test-helper",
                overrides: ["ISO_9945_TEST_HELPER", "POSIX_TEST_HELPER"]
            )
        }

        private static func isExecutable(_ path: Swift::String) -> Bool {
            path.withCString { cPath in
                unsafe access(cPath, X_OK) == 0
            }
        }

        public static func spawn(_ args: Swift::String...) throws(TestExecutable.Failure) -> ISO.`9945`.Kernel.Process.ID {
            try spawn(args)
        }

        public static func spawn(_ args: [Swift::String]) throws(TestExecutable.Failure) -> ISO.`9945`.Kernel.Process.ID {
            guard let path = executablePath() else {
                throw .notFound(TestExecutable.NotFound(name: "iso-9945-test-helper"))
            }
            let allArgs = [path] + args
            let envp: [Swift::String] = []

            do throws(Path.String.Error<ISO.`9945`.Kernel.Process.Error>) {
                return try unsafe Path.scope.array(allArgs, envp) {
                    (
                        argvPtr: UnsafePointer<UnsafePointer<Path.Char>?>,
                        envpPtr: UnsafePointer<UnsafePointer<Path.Char>?>
                    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID in

                    guard let path = unsafe argvPtr[0] else {
                        preconditionFailure("argv always contains the executable path")
                    }
                    return try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(
                        path: path,
                        argv: argvPtr,
                        envp: envpPtr
                    )
                }
            } catch {
                throw .spawn(error)
            }
        }

        /// Waits for `child` with `options`, for at most `limit`.
        ///
        /// The wait polls with `WNOHANG`, so a child that never becomes
        /// reportable cannot hold the test process. Returns `nil` when the
        /// limit passes with nothing to report.
        public static func wait(
            _ child: ISO.`9945`.Kernel.Process.ID,
            within limit: Swift.Duration = .seconds(10),
            options: ISO.`9945`.Kernel.Process.Wait.Options = []
        ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.Wait.Result? {
            let clock = ContinuousClock()
            let deadline = clock.now.advanced(by: limit)

            while true {
                let result = try ISO.`9945`.Kernel.Process.Wait.wait(
                    .process(child),
                    options: options.union([.no.hang])
                )
                if let result { return result }
                guard clock.now < deadline else { return nil }
                usleep(2_000)
            }
        }

        /// Ends `child` with SIGKILL and collects it, so that a failed test
        /// leaves no process behind. SIGKILL also ends a stopped child.
        public static func kill(_ child: ISO.`9945`.Kernel.Process.ID) {
            do throws(ISO.`9945`.Kernel.Signal.Error) {
                try ISO.`9945`.Kernel.Signal.Send.toProcess(.kill, pid: child)
            } catch {
                Issue.record("Could not kill child \(child): \(error)")
                return
            }
            do throws(ISO.`9945`.Kernel.Process.Error) {
                guard try wait(child) != nil else {
                    Issue.record("Child \(child) was not collected after SIGKILL")
                    return
                }
            } catch {
                Issue.record("Could not collect child \(child): \(error)")
            }
        }
    }

#endif
