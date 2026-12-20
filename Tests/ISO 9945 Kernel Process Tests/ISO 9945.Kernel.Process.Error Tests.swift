import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

#if canImport(Darwin)
    import Darwin
#elseif canImport(Glibc)
    import Glibc
#endif

enum `ISO.9945.Kernel.Process.Error Tests` {}

extension `ISO.9945.Kernel.Process.Error Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `ISO.9945.Kernel.Process.Error Tests`.Test.Unit {
    @Test
    func `error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.Process.Error.fork(.posix(1))
        #expect(error is ISO.`9945`.Kernel.Process.Error)
    }

    @Test
    func `error is Sendable`() {
        let error: any Sendable = ISO.`9945`.Kernel.Process.Error.fork(.posix(1))
        #expect(error is ISO.`9945`.Kernel.Process.Error)
    }

    @Test(.timeLimit(.minutes(1)))
    func `error is Equatable`() {
        let code = Error::Error.Code.posix(1)
        #expect(
            ISO.`9945`.Kernel.Process.Error.fork(code) == ISO.`9945`.Kernel.Process.Error.fork(code)
        )
        #expect(
            ISO.`9945`.Kernel.Process.Error.fork(code) != ISO.`9945`.Kernel.Process.Error.wait(code)
        )
    }

    @Test(.timeLimit(.minutes(1)))
    func `code accessor returns underlying code`() {
        let code = Error::Error.Code.posix(42)
        let errors: [ISO.`9945`.Kernel.Process.Error] = [
            .fork(code),
            .execute(code),
            .wait(code),
            .session(code),
            .group(code),
        ]

        for error in errors {
            #expect(error.code == code)
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `isInterrupted returns true for EINTR`() {
        let code = Error::Error.Code.posix(EINTR)
        let error = ISO.`9945`.Kernel.Process.Error.wait(code)
        #expect(error.isInterrupted)

        let nonInterrupted = ISO.`9945`.Kernel.Process.Error.wait(.posix(1))
        #expect(!nonInterrupted.isInterrupted)
    }

    @Test(.timeLimit(.minutes(1)))
    func `all error cases are distinct`() {
        let code = Error::Error.Code.posix(1)
        let cases: [ISO.`9945`.Kernel.Process.Error] = [
            .fork(code),
            .execute(code),
            .wait(code),
            .session(code),
            .group(code),
        ]

        for (i, a) in cases.enumerated() {
            for (j, b) in cases.enumerated() {
                if i != j {
                    #expect(a != b, "Cases at index \(i) and \(j) should be different")
                }
            }
        }
    }
}

extension `ISO.9945.Kernel.Process.Error Tests`.Test.Unit {
    @Test(.timeLimit(.minutes(1)))
    func `semantic classification works`() {
        let resourceLimit = ISO.`9945`.Kernel.Process.Error.fork(.posix(EAGAIN))
        #expect(resourceLimit.semantic == .resourceLimit)

        let noPermission = ISO.`9945`.Kernel.Process.Error.session(.posix(EPERM))
        #expect(noPermission.semantic == .noPermission)

        let noSuchProcess = ISO.`9945`.Kernel.Process.Error.wait(.posix(ESRCH))
        #expect(noSuchProcess.semantic == .noSuchProcess)

        let noChild = ISO.`9945`.Kernel.Process.Error.wait(.posix(ECHILD))
        #expect(noChild.semantic == .noSuchProcess)

        let interrupted = ISO.`9945`.Kernel.Process.Error.wait(.posix(EINTR))
        #expect(interrupted.semantic == .interrupted)

        let invalidArg = ISO.`9945`.Kernel.Process.Error.wait(.posix(EINVAL))
        #expect(invalidArg.semantic == .invalidArgument)
    }
}
