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
        unsafe set.withUnsafeMutablePointer { _ in }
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
}
