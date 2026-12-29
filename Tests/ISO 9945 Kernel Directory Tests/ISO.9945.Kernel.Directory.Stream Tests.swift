#if Directory && Environment
    import ISO_9945
    @testable import ISO_9945_Kernel_Directory
    import ISO_9945_C_Library
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Stream Tests` {

        @Test
        func `an empty directory lists itself and its parent`() throws {
            try Scenario.scratch { root in
                let names = try Scenario.names(of: root)
                #expect(names.count == 2)
                #expect(names[Scenario.name(".")] == .some(.directory))
                #expect(names[Scenario.name("..")] == .some(.directory))
            }
        }

        @Test
        func `a closed stream refuses to read`() throws {
            try Scenario.scratch { root in
                let failure = try Scenario.path(root) { path -> Scenario.Directory.Error? in
                    do throws(Scenario.Directory.Error) {
                        let stream = try Scenario.Directory.open(at: path)
                        stream.close()
                        stream.close()
                        _ = try stream.next()
                        return nil
                    } catch {
                        return error
                    }
                }
                #expect(failure == .closed)
            }
        }

        #if os(Linux)
            @Test
            func `a stream whose descriptor stops being a directory reports the read`() throws {
                let other = unsafe open("/dev/null", O_RDONLY)
                try #require(other >= 0)
                defer { close(other) }
                guard let directory = unsafe opendir("/"), unsafe dup2(other, dirfd(directory)) >= 0 else {
                    Issue.record("the root directory could not be opened")
                    return
                }
                let stream = unsafe Scenario.Directory.Stream(dir: directory)

                #expect(throws: Scenario.Directory.Error.self) { _ = try stream.next() }
            }
        #endif

        @Test
        func `a failed read is an input or output error when the system says so`() {
            errno = EIO
            #expect(Scenario.Directory.Error.currentRead() == .io)

            errno = EBADF
            guard case .platform = Scenario.Directory.Error.currentRead() else {
                Issue.record("Expected a platform error")
                return
            }
        }
    }
#endif
