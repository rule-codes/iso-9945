import Error
import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

@testable @_spi(Syscall) import ISO_9945_Kernel_Signal

private typealias Signal = ISO.`9945`.Kernel.Signal

@Suite
struct `ISO 9945.Kernel.Signal.Value Tests` {
    @Test
    func `a set holds what was put in it`() throws {
        var set = Signal.Set()
        #expect(try !set.contains(.user1))
        try set.insert(.user1)
        #expect(try set.contains(.user1))
        try set.remove(.user1)
        #expect(try !set.contains(.user1))
        #expect(try Signal.Set(.user2).contains(.user2))
        #expect(try Signal.Set([.user1, .user2]).contains(.user1))
        #expect(try Signal.Set.all.contains(.hangup))
        unsafe set.withUnsafeRawPointer { _ in }
        #expect(throws: Signal.Error.self) { try Signal.Set(.init(rawValue: -1)) }
    }

    @Test
    func `numbers and mask operations have distinct descriptions`() {
        #expect(Signal.Number.hangup.description != Signal.Number.user1.description)
        #expect(Signal.Number(rawValue: 4000).description == "signal(4000)")
        #expect(Signal.Mask.How.block.description != Signal.Mask.How.set.description)
        #expect(Signal.Mask.How(rawValue: 4000).description == "how(4000)")
        #expect(Signal.Information.Code(rawValue: 3).rawValue == 3)
        #expect(Signal.Action.Options(rawValue: 0).isEmpty)
    }

    @Test
    func `an action configuration keeps the flags of a default or ignoring handler`() {
        let plain = unsafe Signal.Action.Configuration(handler: .default, flags: [.sigInfo])
        #expect(plain.flags.contains(.sigInfo))
    }

    @Test
    func `the current action and pending set can be read`() throws {
        _ = unsafe try Signal.Action.get(signal: .user1)
        #expect(try !Signal.Mask.pending().contains(.user1))
    }

    @Test
    func `information built from a signal record reads back`() {
        let empty = Signal.Information()
        #expect(empty.number.rawValue == 0)
        #expect(empty.fault == nil)
        var record = unsafe siginfo_t()
        unsafe record.si_signo = SIGSEGV
        unsafe record.si_code = Int32(SEGV_MAPERR)
        let fault = unsafe Signal.Information(pointee: record)
        #expect(fault.number.rawValue == SIGSEGV)
        #expect(fault.sender == nil)
        _ = fault.fault
        unsafe record.si_signo = SIGCHLD
        unsafe record.si_code = Int32(CLD_EXITED)
        #expect(unsafe Signal.Information(pointee: record).sender != nil)
        unsafe record.si_code = 4000
        #expect(unsafe Signal.Information(pointee: record).sender == nil)
        unsafe record.si_signo = SIGUSR1
        unsafe record.si_code = Int32(SI_USER)
        #expect(unsafe Signal.Information(pointee: record).sender != nil)
    }

    @Test
    func `an action read back from its C record is the one that was written`() throws {
        let mask = Signal.Set.all
        func roundTrip(_ handler: Signal.Action.Handler) -> Signal.Action.Configuration {
            unsafe .init(sigaction(.init(handler: handler, mask: mask, flags: [.restart])))
        }
        let ignoring = unsafe roundTrip(.ignore)
        if case .ignore = unsafe ignoring.handler {} else { Issue.record("not ignoring") }
        #expect(ignoring.flags == [.restart])
        #expect(try ignoring.mask.contains(.hangup))

        let plain = unsafe roundTrip(.default)
        if case .default = unsafe plain.handler {} else { Issue.record("not the default") }

        let custom = unsafe roundTrip(.custom { _ in })
        if case .custom = unsafe custom.handler {} else { Issue.record("not a handler") }
        #expect(custom.flags == [.restart])

        let informed = unsafe roundTrip(.customInfo { _, _, _ in })
        if case .customInfo = unsafe informed.handler {} else { Issue.record("not a handler with information") }
        #expect(informed.flags == [.restart, .sigInfo])
    }

    @Test(arguments: [
        (Signal.Number.hangup, "SIGHUP", SIGHUP),
        (Signal.Number.interrupt, "SIGINT", SIGINT),
        (Signal.Number.quit, "SIGQUIT", SIGQUIT),
        (Signal.Number.illegal, "SIGILL", SIGILL),
        (Signal.Number.trap, "SIGTRAP", SIGTRAP),
        (Signal.Number.abort, "SIGABRT", SIGABRT),
        (Signal.Number.bus, "SIGBUS", SIGBUS),
        (Signal.Number.floatingPoint, "SIGFPE", SIGFPE),
        (Signal.Number.kill, "SIGKILL", SIGKILL),
        (Signal.Number.user1, "SIGUSR1", SIGUSR1),
        (Signal.Number.segmentation, "SIGSEGV", SIGSEGV),
        (Signal.Number.user2, "SIGUSR2", SIGUSR2),
        (Signal.Number.pipe, "SIGPIPE", SIGPIPE),
        (Signal.Number.alarm, "SIGALRM", SIGALRM),
        (Signal.Number.terminate, "SIGTERM", SIGTERM),
        (Signal.Number.child, "SIGCHLD", SIGCHLD),
        (Signal.Number.continue, "SIGCONT", SIGCONT),
        (Signal.Number.stop, "SIGSTOP", SIGSTOP),
        (Signal.Number.terminalStop, "SIGTSTP", SIGTSTP),
        (Signal.Number.terminalInput, "SIGTTIN", SIGTTIN),
        (Signal.Number.terminalOutput, "SIGTTOU", SIGTTOU),
        (Signal.Number.urgent, "SIGURG", SIGURG),
        (Signal.Number.cpuLimit, "SIGXCPU", SIGXCPU),
        (Signal.Number.fileLimit, "SIGXFSZ", SIGXFSZ),
        (Signal.Number.virtualAlarm, "SIGVTALRM", SIGVTALRM),
        (Signal.Number.profiling, "SIGPROF", SIGPROF),
        (Signal.Number.windowChange, "SIGWINCH", SIGWINCH),
        (Signal.Number.io, "SIGIO", SIGIO),
    ])
    fileprivate func `a signal has its POSIX name and number`(signal: Signal.Number, name: String, number: Int32) {
        #expect(signal.description == name)
        #expect(signal.rawValue == number)
    }

    @Test
    func `each way to change a mask has its name`() {
        #expect(Signal.Mask.How.block.description == "block")
        #expect(Signal.Mask.How.unblock.description == "unblock")
        #expect(Signal.Mask.How.set.description == "set")
    }

    @Test
    func `an error names the operation that failed`() {
        #expect(Signal.Error.set(.posix(EINVAL)).description == "signal set operation failed: \(Error::Error.Code.posix(EINVAL))")
        #expect(Signal.Error.mask(.posix(EINVAL)).description == "signal mask operation failed: \(Error::Error.Code.posix(EINVAL))")
        #expect(Signal.Error.action(.posix(EINVAL)).description == "signal action operation failed: \(Error::Error.Code.posix(EINVAL))")
        #expect(Signal.Error.send(.posix(EINVAL)).description == "signal send operation failed: \(Error::Error.Code.posix(EINVAL))")
        #expect(Signal.Error(code: .win32(4)) == nil)
        #expect(Signal.Error.send(.win32(4)).semantic == nil)
    }

    @Test
    func `a set refuses a signal that does not exist`() {
        let refusal = Signal.Error.set(.posix(EINVAL))
        let unknown = Signal.Number(rawValue: -1)
        var set = Signal.Set()
        #expect(throws: refusal) { try set.insert(unknown) }
        #expect(throws: refusal) { try set.remove(unknown) }
        #expect(throws: refusal) { _ = try set.contains(unknown) }
    }

    @Test
    func `a handler decides whether its action carries information`() {
        let informed = unsafe Signal.Action.Configuration(handler: .customInfo { _, _, _ in }, flags: [.restart])
        #expect(informed.flags == [.restart, .sigInfo])
        let plain = unsafe Signal.Action.Configuration(handler: .custom { _ in }, flags: [.restart, .sigInfo])
        #expect(plain.flags == [.restart])
    }

    #if os(Linux)
        private static func information(_ signal: Int32, _ code: Int) -> Signal.Information {
            var record = unsafe siginfo_t()
            unsafe record.si_signo = signal
            unsafe record.si_code = Int32(code)
            unsafe record._sifields._sigfault.si_addr = UnsafeMutableRawPointer(bitPattern: 0x1000)
            return unsafe Signal.Information(pointee: record)
        }

        @Test
        func `a fault has its address, and only a fault`() {
            let faults: [(Int32, [Int])] = [
                (SIGSEGV, [Int(SEGV_MAPERR), Int(SEGV_ACCERR)]),
                (SIGBUS, [Int(BUS_ADRALN), Int(BUS_ADRERR), Int(BUS_OBJERR)]),
                (SIGILL, [Int(ILL_ILLOPC), Int(ILL_ILLTRP), Int(ILL_PRVOPC), Int(ILL_PRVREG), Int(ILL_COPROC), Int(ILL_BADSTK)]),
                (
                    SIGFPE,
                    [
                        Int(FPE_INTDIV), Int(FPE_INTOVF), Int(FPE_FLTDIV), Int(FPE_FLTOVF),
                        Int(FPE_FLTUND), Int(FPE_FLTRES), Int(FPE_FLTINV), Int(FPE_FLTSUB),
                    ]
                ),
            ]
            for (signal, codes) in faults {
                for code in codes {
                    #expect(Self.information(signal, code).fault == 0x1000)
                }
                #expect(Self.information(signal, 4000).fault == nil)
            }
            #expect(Self.information(SIGUSR1, Int(SEGV_MAPERR)).fault == nil)
        }

        @Test
        func `a sender is read for a child, a signal of a user and a queued signal`() {
            for code in [CLD_EXITED, CLD_KILLED, CLD_DUMPED, CLD_TRAPPED, CLD_STOPPED, CLD_CONTINUED] {
                #expect(Self.information(SIGCHLD, Int(code)).sender != nil)
                #expect(Self.information(SIGUSR1, Int(code)).sender == nil)
            }
            for code in [SI_USER, SI_QUEUE] {
                var record = unsafe siginfo_t()
                unsafe record.si_signo = SIGUSR1
                unsafe record.si_code = Int32(code)
                unsafe record._sifields._kill.si_pid = 77
                #expect(unsafe Signal.Information(pointee: record).sender == .init(rawValue: 77))
            }
        }
    #endif
}
