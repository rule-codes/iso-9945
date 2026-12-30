#if Directory && Environment
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Directory
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Stream+relative Tests` {

        private typealias Stream = Scenario.Directory.Stream

        @Test
        func `an entry is asked, opened and removed through the directory that holds it`() throws {
            try Scenario.scratch { root in
                _ = try Scenario.create(root + "/sub")
                let descriptor = unsafe open(root + "/file", O_WRONLY | O_CREAT, 0o600 as mode_t)
                try #require(descriptor >= 0)
                close(descriptor)
                let sub = try Scenario.entry("sub", at: root)
                let file = try Scenario.entry("file", at: root)

                try Path.scope(root) { (path: borrowing Path.Borrowed) throws in
                    let parent = try Stream.unfollowed(at: path)

                    #expect(try parent.isDirectory(sub))
                    #expect(try !parent.isDirectory(file))
                    #expect(try parent.open(sub).next() != nil)
                    #expect(throws: Scenario.Directory.Error.notDirectory) { _ = try parent.open(file) }

                    try parent.remove(file)
                    try parent.removeDirectory(sub)

                    #expect(throws: Scenario.Directory.Remove.Error.notFound) { try parent.remove(file) }
                    #expect(throws: Scenario.Directory.Remove.Error.notFound) { try parent.removeDirectory(sub) }
                    #expect(throws: Scenario.Directory.Remove.Error.notFound) { _ = try parent.isDirectory(file) }

                    parent.close()

                    #expect(throws: Scenario.Directory.Error.closed) { _ = try parent.open(sub) }
                    let closed = Scenario.Directory.Remove.Error.platform(.init(code: .posix(EBADF)))
                    #expect(throws: closed) { _ = try parent.isDirectory(sub) }
                    #expect(throws: closed) { try parent.remove(sub) }
                }
            }
        }

        @Test
        func `a link to a directory is not followed`() throws {
            try Scenario.scratch { root in
                let link = root + "/link"
                try #require(unsafe symlink(root, link) == 0)

                _ = try Path.scope(link) { (path: borrowing Path.Borrowed) throws in
                    #expect(throws: Scenario.Directory.Error.notDirectory) { _ = try Stream.unfollowed(at: path) }
                }

                try #require(unsafe unlink(link) == 0)
            }
        }

        @Test
        func `a path through a link to itself leads to no directory`() throws {
            try Scenario.scratch { root in
                let link = root + "/loop"
                try #require(unsafe symlink("loop", link) == 0)

                _ = try Path.scope(link + "/sub") { (path: borrowing Path.Borrowed) throws in
                    #expect(throws: Scenario.Directory.Error.notDirectory) { _ = try Stream.unfollowed(at: path) }
                }

                try #require(unsafe unlink(link) == 0)
            }
        }
    }
#endif
