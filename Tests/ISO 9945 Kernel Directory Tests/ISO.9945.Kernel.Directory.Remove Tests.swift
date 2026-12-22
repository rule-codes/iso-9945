#if Directory && Environment
    import ISO_9945
    import ISO_9945_Kernel_Directory
    import Path
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Remove Tests` {

        @Test
        func `only an empty directory is removed, and only once`() throws {
            try Scenario.scratch { root in
                let outer = root + "/outer"
                let inner = outer + "/inner"
                _ = try Scenario.create(outer)
                _ = try Scenario.create(inner)

                #expect(try Scenario.remove(outer) == .notEmpty)
                #expect(try Scenario.remove(inner) == nil)
                #expect(try Scenario.remove(outer) == nil)
                #expect(try Scenario.remove(outer) == .notFound)
            }
        }
    }
#endif
