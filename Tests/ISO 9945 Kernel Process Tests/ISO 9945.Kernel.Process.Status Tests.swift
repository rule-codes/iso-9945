import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

enum `ISO.9945.Kernel.Process.Status Tests` {}

extension `ISO.9945.Kernel.Process.Status Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `ISO.9945.Kernel.Process.Status Tests`.Test.Unit {
    @Test
    func `status is RawRepresentable`() {
        let status = ISO.`9945`.Kernel.Process.Status(rawValue: 0)
        #expect(status.rawValue == 0)
    }

    @Test
    func `status is Sendable`() {
        let status: any Sendable = ISO.`9945`.Kernel.Process.Status(rawValue: 0)
        #expect(status is ISO.`9945`.Kernel.Process.Status)
    }

    @Test
    func `status is Equatable`() {
        #expect(
            ISO.`9945`.Kernel.Process.Status(rawValue: 0)
                == ISO.`9945`.Kernel.Process.Status(rawValue: 0)
        )
        #expect(
            ISO.`9945`.Kernel.Process.Status(rawValue: 0)
                != ISO.`9945`.Kernel.Process.Status(rawValue: 1)
        )
    }

    @Test
    func `status is Hashable`() {
        let status = ISO.`9945`.Kernel.Process.Status(rawValue: 42)
        var set = Set<ISO.`9945`.Kernel.Process.Status>()
        set.insert(status)
        #expect(set.contains(status))
    }
}

extension `ISO.9945.Kernel.Process.Status Tests`.Test.Unit {
    @Test
    func `Classification cases are distinct`() {
        let signal = ISO.`9945`.Kernel.Signal.Number(rawValue: 9)
        let cases: [ISO.`9945`.Kernel.Process.Status.Classification] = [
            .exited(code: 0),
            .signaled(signal: signal, false),
            .stopped(signal: signal),
            .continued,
        ]

        for (i, a) in cases.enumerated() {
            for (j, b) in cases.enumerated() {
                if i != j {
                    #expect(a != b, "Cases at index \(i) and \(j) should be different")
                }
            }
        }
    }

    @Test
    func `exited classifications with different codes are different`() {
        #expect(
            ISO.`9945`.Kernel.Process.Status.Classification.exited(code: 0)
                != ISO.`9945`.Kernel.Process.Status.Classification.exited(code: 1)
        )
    }

    @Test
    func `signaled classifications with different signals are different`() {
        let sig9 = ISO.`9945`.Kernel.Signal.Number(rawValue: 9)
        let sig15 = ISO.`9945`.Kernel.Signal.Number(rawValue: 15)
        #expect(
            ISO.`9945`.Kernel.Process.Status.Classification.signaled(signal: sig9, false)
                != ISO.`9945`.Kernel.Process.Status.Classification.signaled(signal: sig15, false)
        )
    }

    @Test
    func `signaled classifications with different core dump are different`() {
        let sig = ISO.`9945`.Kernel.Signal.Number(rawValue: 9)
        #expect(
            ISO.`9945`.Kernel.Process.Status.Classification.signaled(signal: sig, false)
                != ISO.`9945`.Kernel.Process.Status.Classification.signaled(signal: sig, true)
        )
    }
}

extension `ISO.9945.Kernel.Process.Status Tests`.Test.Unit {
    @Test
    func `an exit status classifies with its exit code`() {
        let status = ISO.`9945`.Kernel.Process.Status(rawValue: 3 << 8)
        #expect(status.classification == .exited(code: 3))
        #expect(!status.core.dumped)
        #expect(!ISO.`9945`.Kernel.Process.Status(rawValue: 0x80).core.dumped)
        #expect(status.terminating.signal == nil)
        #expect(status.stop.signal == nil)
    }

    @Test
    func `a signaled status names the signal and whether it dumped core`() throws {
        let killed = ISO.`9945`.Kernel.Process.Status(rawValue: 9)
        let dumped = ISO.`9945`.Kernel.Process.Status(rawValue: 11 | 0x80)
        let first = try #require(killed.terminating.signal)
        let second = try #require(dumped.terminating.signal)
        #expect(first.rawValue == 9)
        #expect(killed.classification == .signaled(signal: first, false))
        #expect(dumped.classification == .signaled(signal: second, true))
        #expect(killed.exit.code == nil)
    }

    @Test
    func `a status no wait returns is read as the system's own macros read it`() {
        #if canImport(Darwin)
            #expect(ISO.`9945`.Kernel.Process.Status(rawValue: 0xff).classification == .stopped(signal: .init(rawValue: 0)))
        #else
            #expect(ISO.`9945`.Kernel.Process.Status(rawValue: 0xff).classification == nil)
        #endif
    }

    @Test
    func `a stopped status names the stop signal`() throws {
        let status = ISO.`9945`.Kernel.Process.Status(rawValue: (22 << 8) | 0x7f)
        let signal = try #require(status.stop.signal)
        #expect(signal.rawValue == 22)
        #expect(status.classification == .stopped(signal: signal))
    }

    #if os(Linux)
        @Test
        func `a continued status classifies as continued`() {
            #expect(ISO.`9945`.Kernel.Process.Status(rawValue: 0xffff).classification == .continued)
        }
    #endif
}
