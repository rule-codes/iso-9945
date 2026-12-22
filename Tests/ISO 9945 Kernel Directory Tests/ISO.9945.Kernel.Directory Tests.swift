#if Directory && Environment
    import ISO_9945
    import ISO_9945_Kernel_Directory
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory Tests` {

        @Test(arguments: [
            ("/nonexistent/directory", ISO.`9945`.Kernel.Directory.Error.notFound),
            ("/dev/null", .notDirectory),
        ])
        func `only a directory that exists is opened`(text: Swift::String, expected: ISO.`9945`.Kernel.Directory.Error) throws {
            let failure = try Scenario.failure(text) { path throws(Scenario.Directory.Error) in
                _ = try Scenario.Directory.open(at: path)
            }
            #expect(failure == expected)
        }
    }
#endif
