#if os(macOS) || os(Linux)
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    import Synchronization
    import Standard_Library_Extensions_Test_Support
    import Testing

    @testable @_spi(Syscall) import ISO_9945_Kernel_Signal

    private typealias Signal = ISO.`9945`.Kernel.Signal

    private let arrivals = Atomic<Int>(0)

    @Suite
    struct `ISO 9945.Kernel.Signal.Process State Tests` {
        @Test
        func `setting an action returns the previous one`() async {
            await #expect(processExitsWith: .success) {
                _ = unsafe try Signal.Action.set(signal: .urgent, .init(handler: .ignore))
                let ignoring = unsafe try Signal.Action.set(signal: .urgent, .init(handler: .default))
                #expect(!ignoring.flags.contains(.sigInfo))
                if case .ignore = unsafe ignoring.handler {} else { Issue.record("not ignoring") }
                let plain = unsafe try Signal.Action.get(signal: .urgent)
                if case .default = unsafe plain.handler {} else { Issue.record("not the default") }
            }
        }

        @Test
        func `an action for a signal that cannot have one is refused`() async {
            await #expect(processExitsWith: .success) {
                #expect(throws: Signal.Error.action(.posix(EINVAL))) {
                    _ = unsafe try Signal.Action.set(signal: .kill, .init(handler: .ignore))
                }
                #expect(throws: Signal.Error.action(.posix(EINVAL))) {
                    _ = unsafe try Signal.Action.get(signal: .init(rawValue: -1))
                }
            }
        }

        @Test
        func `a blocked signal is pending, and in the previous mask of the next change`() async {
            await #expect(processExitsWith: .success) {
                let thread = try ISO.`9945`.Kernel.Thread.create {
                    do throws(Signal.Error) {
                        _ = try Signal.Mask.change(.set, signals: Signal.Set())
                        let original = try Signal.Mask.change(.block, signals: Signal.Set(.user1))
                        #expect(try !original.contains(.user1))
                        try Signal.Send.toSelf(.user1)
                        #expect(try Signal.Mask.pending().contains(.user1))
                        _ = unsafe try Signal.Action.set(signal: .user1, .init(handler: .ignore))
                        let blocked = try Signal.Mask.change(.set, signals: original)
                        #expect(try blocked.contains(.user1))
                        #expect(try !Signal.Mask.pending().contains(.user1))
                    } catch {
                        Issue.record(error)
                    }
                }
                try thread.join()
            }
        }

        @Test
        func `an unknown way to change the mask is refused`() {
            #expect(throws: Signal.Error.mask(.posix(EINVAL))) {
                _ = try Signal.Mask.change(.init(rawValue: 4000), signals: Signal.Set(.urgent))
            }
        }

        @Test(.hang)
        func `a signal is sent to itself, to the process and to its group`() async {
            await #expect(processExitsWith: .success) {
                #expect(setpgid(0, 0) == 0)
                _ = try Signal.Mask.change(.set, signals: Signal.Set())
                let handler = unsafe Signal.Action.Configuration(handler: .custom { _ in arrivals.wrappingAdd(1, ordering: .releasing) })
                _ = unsafe try Signal.Action.set(signal: .urgent, handler)
                try Signal.Send.toSelf(.urgent)
                while arrivals.load(ordering: .acquiring) < 1 { sched_yield() }
                try Signal.Send.toProcess(.urgent, pid: .current)
                while arrivals.load(ordering: .acquiring) < 2 { sched_yield() }
                try Signal.Send.toGroup(.urgent, pgid: .current)
                while arrivals.load(ordering: .acquiring) < 3 { sched_yield() }
            }
        }

        @Test
        func `a signal that does not exist, and a group that means every process, are refused`() {
            let refusal = Signal.Error.send(.posix(EINVAL))
            let unknown = Signal.Number(rawValue: -1)
            #expect(throws: refusal) { try Signal.Send.toSelf(unknown) }
            #expect(throws: refusal) { try Signal.Send.toProcess(unknown, pid: .current) }
            #expect(throws: refusal) { try Signal.Send.toGroup(unknown, pgid: .current) }
            #expect(throws: refusal) { try Signal.Send.toGroup(unknown, pgid: .init(_unchecked: 1)) }
            #expect(throws: refusal) { try Signal.Send.toGroup(unknown, pgid: .init(_unchecked: .min)) }
        }
    }
#endif
