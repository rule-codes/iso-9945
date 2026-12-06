import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.Socket.Shutdown.Error Tests` {}

extension `ISO.9945.Kernel.Socket.Shutdown.Error Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.Error Tests`.Test.Unit {

    @Test
    func `platform case exists`() {
        let platformError = Error::Error(code: .posix(999))
        let error = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(platformError)
        if case .platform(let e) = error {
            #expect(e == platformError)
        } else {
            Issue.record("Expected .platform case")
        }
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.Error Tests`.Test.Unit {
    @Test
    func `Error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(
            Error::Error(code: .posix(1))
        )
        #expect(error is ISO.`9945`.Kernel.Socket.Shutdown.Error)
    }

    @Test
    func `Error is Sendable`() {
        let value: any Sendable = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(
            Error::Error(code: .posix(1))
        )
        #expect(value is ISO.`9945`.Kernel.Socket.Shutdown.Error)
    }

    @Test
    func `Error is Equatable`() {
        let a = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(
            Error::Error(code: .posix(1))
        )
        let b = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(
            Error::Error(code: .posix(1))
        )
        let c = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(
            Error::Error(code: .posix(2))
        )
        #expect(a == b)
        #expect(a != c)
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.Error Tests`.Test.Unit {
    @Test
    func `platform error description`() {
        let platformError = Error::Error(code: .posix(42))
        let error = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(platformError)
        #expect(!error.description.isEmpty)
    }
}

extension `ISO.9945.Kernel.Socket.Shutdown.Error Tests`.Test.`Edge Case` {
    @Test
    func `Same case with different values are not equal`() {
        let a = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(
            Error::Error(code: .posix(1))
        )
        let b = ISO.`9945`.Kernel.Socket.Shutdown.Error.platform(
            Error::Error(code: .posix(2))
        )
        #expect(a != b)
    }
}
