#if File
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_Test_Support
    import Tagged
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    @Suite
    struct `ISO.9945.Kernel.Pipe Tests` {

        @Test
        func `both ends of a pipe close on exec`() throws {
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            let ends = pipe.underlying
            #expect(fcntl(ends.first._rawValue, F_GETFD) & FD_CLOEXEC != 0)
            #expect(fcntl(ends.second._rawValue, F_GETFD) & FD_CLOEXEC != 0)
        }
    }
#endif
