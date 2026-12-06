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
