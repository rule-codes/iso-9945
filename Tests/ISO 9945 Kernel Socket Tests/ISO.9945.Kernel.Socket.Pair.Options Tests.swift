#if Socket && File
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Testing

    import ISO_9945_C_Library

    @Suite struct `ISO.9945.Kernel.Socket.Pair.Options Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket

        @Test(arguments: [[], .nonBlock, .closeOnExec, .asyncDefault] as [Socket.Options])
        func `both ends of a pair have exactly the stated options`(_ options: Socket.Options) throws {
            let pair = try Socket.Pair.create(kind: .stream, options: options)
            for end in [pair.first._rawValue, pair.second._rawValue] {
                #expect((fcntl(end, F_GETFL) & O_NONBLOCK != 0) == options.contains(.nonBlock))
                #expect((fcntl(end, F_GETFD) & FD_CLOEXEC != 0) == options.contains(.closeOnExec))
            }
        }
    }
#endif
