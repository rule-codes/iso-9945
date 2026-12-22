import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

@testable @_spi(Syscall) import ISO_9945_Kernel_Signal

private typealias Signal = ISO.`9945`.Kernel.Signal

@Suite(.enabled(if: unsafe getenv("GITHUB_ACTIONS") != nil))
struct `ISO 9945.Kernel.Signal.Process State Tests` {
    @Test
    func `setting an action returns the previous one`() throws {
        let previous = unsafe try Signal.Action.set(signal: .urgent, unsafe .init(handler: .ignore))
        let ignoring = unsafe try Signal.Action.set(signal: .urgent, previous)
        let flags = ignoring.flags
        #expect(!flags.contains(.sigInfo))
    }

    @Test
    func `a blocked signal is in the previous mask of the next change`() throws {
        let original = try Signal.Mask.change(.block, signals: Signal.Set(.urgent))
        let blocked = try Signal.Mask.change(.set, signals: original)
        #expect(try blocked.contains(.urgent))
    }

    @Test
    func `the process sends itself a signal`() throws {
        #expect(throws: Never.self) {
            try Signal.Send.toSelf(.urgent)
            try Signal.Send.toProcess(.urgent, pid: .current)
        }
    }

    @Test
    func `the process signals its own group`() {
        let group = ISO.`9945`.Kernel.Process.Group.ID.current
        do throws(Signal.Error) {
            try Signal.Send.toGroup(.urgent, pgid: group)
        } catch {
            #expect(group.underlying == 1)
        }
    }
}
