#if (os(macOS) || os(Linux)) && Lock && File

    import Path
    import Error
    import ISO_9945
    import ISO_9945_Kernel_Process
    import ISO_9945_Kernel_Thread
    @_spi(Syscall) import ISO_9945_Kernel_Lock
    @_spi(Syscall) import ISO_9945_Kernel_File

    @main
    struct LockHelper {
        static func main() {
            let args = CommandLine.arguments

            guard args.count >= 3 else {
                print("Usage: iso-9945-lock-helper <path> <milliseconds>")
                ISO.`9945`.Kernel.Process.Exit.now(1)
            }

            let path = args[1]
            guard let milliseconds = Int(args[2]), milliseconds > 0 else {
                print("Error: milliseconds must be a positive integer")
                ISO.`9945`.Kernel.Process.Exit.now(1)
            }

            let failure: Swift::String?
            do throws(Path.String.Conversion.Error) {
                failure = try Path.scope(path) { (kernelPath: borrowing Path.Borrowed) -> Swift::String? in
                    do throws(ISO.`9945`.Kernel.File.Open.Error) {
                        let fd = try ISO.`9945`.Kernel.File.Open.open(
                            path: kernelPath,
                            mode: .readWrite,
                            permissions: 0,
                            options: []
                        )
                        return hold(fd, forMilliseconds: milliseconds)
                    } catch {
                        return "\(error)"
                    }
                }
            } catch {
                failure = "\(error)"
            }

            if let failure {
                print("Error: \(failure)")
                ISO.`9945`.Kernel.Process.Exit.now(1)
            }
            print("RELEASED")
            ISO.`9945`.Kernel.Process.Exit.now(0)
        }

        /// Locks `fd` exclusively, holds the lock for `milliseconds`, then unlocks; returns the failure, if any.
        private static func hold(
            _ fd: borrowing ISO.`9945`.Kernel.Descriptor,
            forMilliseconds milliseconds: Int
        ) -> Swift::String? {
            do throws(ISO.`9945`.Kernel.Lock.Error) {
                try ISO.`9945`.Kernel.Lock.lock(fd: fd._rawValue, range: .file, kind: .exclusive)
            } catch {
                return "\(error)"
            }
            defer {
                do {
                    try ISO.`9945`.Kernel.Lock.unlock(fd: fd._rawValue, range: .file)
                } catch {
                }
            }

            print("LOCKED")

            _ = ISO.`9945`.Kernel.Thread.sleep(.milliseconds(milliseconds))
            return nil
        }
    }

#else

    @main
    enum LockHelper {
        static func main() {}
    }

#endif
