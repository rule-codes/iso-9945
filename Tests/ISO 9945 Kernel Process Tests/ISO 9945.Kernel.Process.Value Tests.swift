#if os(Linux)
    import Error
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) import ISO_9945_Kernel_Process
    import Testing

    private typealias Process = ISO.`9945`.Kernel.Process

    @Suite
    struct `ISO 9945.Kernel.Process.Value Tests` {
        @Test
        func `errors, kinds and options describe themselves`() throws {
            #expect(!Process.Error.fork(.EIO).description.isEmpty)
            #expect(Process.Wait.Kind(rawValue: 1).rawValue == 1)
            #expect(Process.Wait.Options.no.wait != Process.Wait.Options.no.hang)
            _ = try Process.Session.id(of: Process.ID.current)
        }

        @Test
        func `an open action can be listed for a later spawn`() throws {
            var actions = try Process.Spawn.Actions()
            let path: [UInt8] = Array("/dev/null".utf8) + [0]
            try path.withUnsafeBufferPointer { buffer in
                try unsafe actions.add(open: .stdin, path: buffer.baseAddress!, flags: 0, mode: 0)
            }
        }
    }
#endif
