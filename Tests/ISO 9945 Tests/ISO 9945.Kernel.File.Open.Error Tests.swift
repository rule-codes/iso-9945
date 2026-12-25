@_spi(Syscall) import ISO_9945
import ISO_9945_C_Library
@_spi(Syscall) import ISO_9945_Kernel_File
import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.File.Open.Error Tests` {}

extension `ISO.9945.Kernel.File.Open.Error Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.File.Open.Error Tests`.Test.Unit {
    @Test
    func `path case stores Path.Resolution.Error`() {
        let pathError = Path.Resolution.Error.notFound
        let error = ISO.`9945`.Kernel.File.Open.Error.path(pathError)
        if case .path(let stored) = error {
            #expect(stored == pathError)
        } else {
            Issue.record("Expected .path case")
        }
    }

    @Test
    func `handle case stores Descriptor.Validity.Error`() {
        let handleError = ISO.`9945`.Kernel.Descriptor.Validity.Error.invalid
        let error = ISO.`9945`.Kernel.File.Open.Error.handle(handleError)
        if case .handle(let stored) = error {
            #expect(stored == handleError)
        } else {
            Issue.record("Expected .handle case")
        }
    }

    @Test
    func `platform case stores Error::Error`() {
        let code = Error::Error.Code.posix(999)
        let unmappedError = Error::Error(code: code)
        let error = ISO.`9945`.Kernel.File.Open.Error.platform(unmappedError)
        if case .platform(let stored) = error {
            #expect(stored == unmappedError)
        } else {
            Issue.record("Expected .platform case")
        }
    }
}

extension `ISO.9945.Kernel.File.Open.Error Tests`.Test.Unit {
    @Test
    func `path description format`() {
        let error = ISO.`9945`.Kernel.File.Open.Error.path(.notFound)
        #expect(error.description.contains("path:"))
    }

    @Test
    func `handle description format`() {
        let error = ISO.`9945`.Kernel.File.Open.Error.handle(.invalid)
        #expect(error.description.contains("handle:"))
    }
}

extension `ISO.9945.Kernel.File.Open.Error Tests`.Test.Unit {
    @Test
    func `Error conforms to Swift.Error`() {
        let error: any Swift::Error = ISO.`9945`.Kernel.File.Open.Error.path(.notFound)
        #expect(error is ISO.`9945`.Kernel.File.Open.Error)
    }

    @Test
    func `Error is Sendable`() {
        let error: any Sendable = ISO.`9945`.Kernel.File.Open.Error.path(.notFound)
        #expect(error is ISO.`9945`.Kernel.File.Open.Error)
    }

    @Test
    func `Error is Equatable`() {
        let a = ISO.`9945`.Kernel.File.Open.Error.path(.notFound)
        let b = ISO.`9945`.Kernel.File.Open.Error.path(.notFound)
        let c = ISO.`9945`.Kernel.File.Open.Error.path(.exists)
        #expect(a == b)
        #expect(a != c)
    }
}

extension `ISO.9945.Kernel.File.Open.Error Tests`.Test.`Edge Case` {
    @Test
    func `all cases are distinct`() {
        let cases: [ISO.`9945`.Kernel.File.Open.Error] = [
            .path(.notFound),
            .handle(.invalid),
            .platform(Error::Error(code: .posix(1))),
        ]

        for i in (0..<cases.count) {
            for j in ((i + 1)..<cases.count) {
                #expect(cases[i] != cases[j])
            }
        }
    }

    @Test
    func `equal errors are one member of a set`() {
        let errors: Set<ISO.`9945`.Kernel.File.Open.Error> = [
            .path(.notFound),
            .path(.notFound),
            .handle(.invalid),
            .platform(Error::Error(code: .posix(1))),
        ]
        #expect(errors.count == 3)
    }

    @Test
    func `path resolution cases are distinct`() {
        let notFound = ISO.`9945`.Kernel.File.Open.Error.path(.notFound)
        let exists = ISO.`9945`.Kernel.File.Open.Error.path(.exists)
        let isDirectory = ISO.`9945`.Kernel.File.Open.Error.path(.isDirectory)
        #expect(notFound != exists)
        #expect(exists != isDirectory)
    }
}

extension `ISO.9945.Kernel.File.Open.Error Tests`.Test.Unit {
    @Test
    func `permission-classed code (EACCES) folds into platform`() {
        let error = ISO.`9945`.Kernel.File.Open.Error(code: .posix(EACCES))
        if case .platform = error {

        } else {
            Issue.record("Expected .platform case for EACCES")
        }
    }

    @Test
    func `space-classed code (ENOSPC) folds into platform`() {
        let error = ISO.`9945`.Kernel.File.Open.Error(code: .posix(ENOSPC))
        if case .platform = error {

        } else {
            Issue.record("Expected .platform case for ENOSPC")
        }
    }

    @Test
    func `io-classed code (EIO) folds into platform`() {
        let error = ISO.`9945`.Kernel.File.Open.Error(code: .posix(EIO))
        if case .platform = error {

        } else {
            Issue.record("Expected .platform case for EIO")
        }
    }
}

extension `ISO.9945.Kernel.File.Open.Error Tests`.Test.Unit {
    @Test(arguments: [
        ENOENT, EEXIST, EISDIR, ENOTDIR, ENOTEMPTY, ELOOP, EXDEV, ENAMETOOLONG,
        EBADF, EMFILE, ENFILE, EACCES, EPERM,
    ])
    func `an error keeps the number it was made from`(number: Int32) {
        #expect(ISO.`9945`.Kernel.File.Open.Error(code: .posix(number)).code == .posix(number))
    }
}
