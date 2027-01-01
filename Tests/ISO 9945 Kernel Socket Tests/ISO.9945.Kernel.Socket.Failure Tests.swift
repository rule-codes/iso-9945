#if Socket && File
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import Standard_Library_Extensions_Test_Support
    import Testing

    import ISO_9945_C_Library

    @Suite struct `ISO.9945.Kernel.Socket.Failure Tests` {
        typealias Socket = ISO.`9945`.Kernel.Socket
        typealias Control = ISO.`9945`.Kernel.Socket.Message.Control

        static let notASocket = Socket.Error(code: .posix(ENOTSOCK))

        static func file() -> ISO.`9945`.Kernel.Descriptor {
            ISO.`9945`.Kernel.Descriptor(_rawValue: unsafe open("/dev/null", O_RDONLY))
        }

        static func readNothing(from descriptor: borrowing ISO.`9945`.Kernel.Descriptor) throws(Socket.Error) {
            let nothing = unsafe UnsafeMutableRawBufferPointer(start: nil, count: 0)
            _ = unsafe try Socket.Option.get(descriptor, level: .socket, name: .type, into: nothing)
        }

        @Test
        func `a file is refused where a socket is asked for`() {
            #expect(throws: Self.notASocket) { _ = try Socket.Accept.accept(Self.file()).length }
            #expect(throws: Self.notASocket) { try Socket.Listen.listen(Self.file()) }
            #expect(throws: Self.notASocket) { _ = try Socket.Name.local(Self.file()) }
            #expect(throws: Self.notASocket) { _ = try Socket.Name.peer(Self.file()) }
            #expect(throws: Self.notASocket) { _ = try Socket.getError(Self.file()) }
            #expect(throws: Self.notASocket) {
                let _: Int32 = try Socket.Option.get(Self.file(), level: .socket, name: .type)
            }
            #expect(throws: Self.notASocket) {
                try Socket.Option.set(Self.file(), level: .socket, name: .keepAlive, to: .enabled)
            }
            #expect(throws: Self.notASocket) {
                let _: Socket.Option.Linger = try Socket.Option.get(Self.file(), level: .socket, name: .linger)
            }
            #expect(throws: Self.notASocket) {
                try Socket.Option.set(Self.file(), level: .socket, name: .linger, value: .disabled)
            }
            #expect(throws: Self.notASocket) {
                try Self.readNothing(from: Self.file())
            }
            #expect(throws: Self.notASocket) {
                _ = try [Byte](capacity: 1) { output in _ = try Socket.Receive.datagram(Self.file(), into: &output) }
            }
            #expect(throws: Self.notASocket) {
                var control: [Control] = []
                _ = try [Byte](capacity: 1) { output in
                    _ = try Socket.Receive.datagram(Self.file(), into: &output, control: &control)
                }
            }
        }

        @Test
        func `a kind that the kernel does not know is refused`() {
            #expect(throws: Socket.Error.self) {
                _ = try Socket.Create.create(domain: .inet, kind: .init(rawValue: 12_345)).isValid
            }
            #expect(throws: Socket.Error.self) {
                _ = try Socket.Create.create(domain: .inet, kind: .init(rawValue: 12_345), options: []).isValid
            }
            #expect(throws: Socket.Error.self) {
                _ = try Socket.Pair.create(kind: .init(rawValue: 12_345)).first.isValid
            }
        }

        @Test
        func `an IPv4 socket refuses an IPv6 group`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
            let group = Socket.Address.IPv6(segments: (0xFF15, 0, 0, 0, 0, 0, 0, 0x1234))
            #expect(throws: Socket.Error.self) { try Socket.Membership.ipv6(group: group).join(socket) }
        }

        #if canImport(Glibc)
            @Test
            func `sending to a peer that is gone throws and leaves the process alive`() async {
                await #expect(processExitsWith: .success) { try `ISO.9945.Kernel.Socket.Failure Tests`.brokenPipe() }
            }

            static func brokenPipe() throws {
                _ = signal(SIGPIPE, SIG_DFL)
                let broken = Socket.Error(code: .posix(EPIPE))
                let pair = try Socket.Pair.create()
                try Socket.Shutdown.shutdown(pair.first, how: .write)
                let message = [Byte](utf8: "a")
                #expect(throws: broken) { _ = try Socket.Send.send(pair.first, from: message.span) }
                #expect(throws: broken) { _ = try Socket.Send.send(pair.first, from: message.span, control: []) }
                #expect(throws: broken) {
                    var header = Socket.Message.Header()
                    _ = try Socket.Send.message(pair.first, header: &header)
                }
            }

            @Test
            func `without a free descriptor no pair is made and no interface is listed`() async {
                await #expect(processExitsWith: .success) { try `ISO.9945.Kernel.Socket.Failure Tests`.withoutDescriptors() }
            }

            @Test(.hang)
            func `a connect that a signal ends is reported as interrupted`() async {
                await #expect(processExitsWith: .success) { try `ISO.9945.Kernel.Socket.Failure Tests`.interruptedConnect() }
            }

            static func withoutDescriptors() throws {
                let none = Socket.Error(code: .posix(EMFILE))
                var limit = rlimit()
                _ = unsafe getrlimit(__rlimit_resource_t(RLIMIT_NOFILE.rawValue), &limit)
                let before = limit
                limit.rlim_cur = 0
                _ = unsafe setrlimit(__rlimit_resource_t(RLIMIT_NOFILE.rawValue), &limit)
                let pair = #expect(throws: none) { _ = try Socket.Pair.create().first.isValid }
                let interfaces = #expect(throws: none) { _ = try Socket.Interface.all() }
                limit = before
                _ = unsafe setrlimit(__rlimit_resource_t(RLIMIT_NOFILE.rawValue), &limit)
                #expect(pair == none)
                #expect(interfaces == none)
            }

            static func interruptedConnect() throws {
                let path = Swift::String(decoding: Array("/tmp/iso9945-interrupted-\(getpid()).sock".utf8), as: UTF8.self)
                defer { _ = unsafe unlink(path) }
                let address = try Socket.Address.Unix(path: .init(path))
                let listener = try Socket.Create.create(domain: .unix, kind: .stream)
                try Socket.Bind.bind(listener, address: address)
                try Socket.Listen.listen(listener, backlog: 0)
                let first = try Socket.Create.create(domain: .unix, kind: .stream)
                try Socket.Connect.connect(first, address: address)

                let second = try Socket.Create.create(domain: .unix, kind: .stream)
                try Socket.Option.set(second, level: .socket, name: .sendTimeout, value: Duration.seconds(3600))
                _ = signal(SIGUSR1) { _ in }
                var heard = sigset_t()
                _ = unsafe sigemptyset(&heard)
                _ = unsafe sigaddset(&heard, SIGUSR1)
                _ = unsafe pthread_sigmask(SIG_UNBLOCK, &heard, nil)
                var signaller = pthread_t()
                let target = unsafe UnsafeMutableRawPointer(bitPattern: UInt(pthread_self()))
                _ = unsafe pthread_create(
                    &signaller,
                    nil,
                    { target in
                        while true {
                            _ = pthread_kill(pthread_t(UInt(bitPattern: target)), SIGUSR1)
                            _ = sched_yield()
                            pthread_testcancel()
                        }
                    },
                    target
                )
                #expect(throws: Socket.Error.interrupted) {
                    try Socket.Connect.connect(second, address: address)
                }
                _ = pthread_cancel(signaller)
                _ = pthread_join(signaller, nil)
            }
        #endif
    }
#endif
