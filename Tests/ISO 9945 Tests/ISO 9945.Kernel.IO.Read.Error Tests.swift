import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.IO.Read.Error Tests` {}

extension `ISO.9945.Kernel.IO.Read.Error Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.IO.Read.Error Tests`.Test.Unit {
    @Test
    func `handle case stores Descriptor.Validity.Error`() {
        let validityError = ISO.`9945`.Kernel.Descriptor.Validity.Error.invalid
        let error = ISO.`9945`.Kernel.IO.Read.Error.handle(validityError)
        if case .handle(let stored) = error {
            #expect(stored == validityError)
        } else {
            Issue.record("Expected .handle case")
        }
    }

    @Test
    func `blocking case stores IO.Blocking.Error`() {
        let blockingError = ISO.`9945`.Kernel.IO.Blocking.Error.wouldBlock
        let error = ISO.`9945`.Kernel.IO.Read.Error.blocking(blockingError)
        if case .blocking(let stored) = error {
            #expect(stored == blockingError)
        } else {
            Issue.record("Expected .blocking case")
        }
    }

    @Test
    func `platform case stores Error::Error`() {
        let code = Error::Error.Code.posix(999)
        let unmappedError = Error::Error(code: code)
        let error = ISO.`9945`.Kernel.IO.Read.Error.platform(unmappedError)
        if case .platform(let stored) = error {
            #expect(stored == unmappedError)
        } else {
            Issue.record("Expected .platform case")
        }
    }
}

extension `ISO.9945.Kernel.IO.Read.Error Tests`.Test.Unit {
    @Test
    func `handle description format`() {
        let error = ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)
        #expect(error.description.contains("handle:"))
    }

    @Test
    func `blocking description format`() {
        let error = ISO.`9945`.Kernel.IO.Read.Error.blocking(.wouldBlock)
        #expect(error.description.contains("blocking:"))
    }
}

extension `ISO.9945.Kernel.IO.Read.Error Tests`.Test.Unit {
    @Test
    func `Error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)
        #expect(error is ISO.`9945`.Kernel.IO.Read.Error)
    }

    @Test
    func `Error is Sendable`() {
        let error: any Sendable = ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)
        #expect(error is ISO.`9945`.Kernel.IO.Read.Error)
    }

    @Test
    func `Error is Equatable - same case same value`() {
        let a = ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)
        let b = ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)
        #expect(a == b)
    }

    @Test
    func `Error is Equatable - same case different value`() {
        let a = ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)
        let b = ISO.`9945`.Kernel.IO.Read.Error.handle(.limit(.process))
        #expect(a != b)
    }

    @Test
    func `Error is Equatable - different cases`() {
        let a = ISO.`9945`.Kernel.IO.Read.Error.handle(.invalid)
        let b = ISO.`9945`.Kernel.IO.Read.Error.blocking(.wouldBlock)
        #expect(a != b)
    }
}

extension `ISO.9945.Kernel.IO.Read.Error Tests`.Test.`Edge Case` {
    @Test
    func `all cases are distinct`() {
        let cases: [ISO.`9945`.Kernel.IO.Read.Error] = [
            .handle(.invalid),
            .blocking(.wouldBlock),
            .platform(Error::Error(code: .posix(1))),
        ]

        for i in (0..<cases.count) {
            for j in ((i + 1)..<cases.count) {
                #expect(cases[i] != cases[j])
            }
        }
    }
}

#if canImport(Darwin)
    import Darwin
#elseif canImport(Glibc)
    import Glibc
#elseif canImport(Musl)
    import Musl
#endif

extension `ISO.9945.Kernel.IO.Read.Error Tests`.Test.Unit {
    @Test
    func `broken-classed code (EPIPE) folds into platform`() {
        let error = ISO.`9945`.Kernel.IO.Read.Error(code: .posix(EPIPE))
        if case .platform = error {

        } else {
            Issue.record("Expected .platform case for EPIPE")
        }
    }

    @Test
    func `reset-classed code (ECONNRESET) folds into platform`() {
        let error = ISO.`9945`.Kernel.IO.Read.Error(code: .posix(ECONNRESET))
        if case .platform = error {

        } else {
            Issue.record("Expected .platform case for ECONNRESET")
        }
    }

    @Test
    func `hardware-classed code (EIO) folds into platform`() {
        let error = ISO.`9945`.Kernel.IO.Read.Error(code: .posix(EIO))
        if case .platform = error {

        } else {
            Issue.record("Expected .platform case for EIO")
        }
    }
}
