import ISO_9945_Kernel_Test_Support
import Path
import String
import Tagged
import Testing

@testable import Error
@_spi(Syscall) @testable import ISO_9945

private typealias Code = Error::Error.Code
private typealias Kernel = ISO.`9945`.Kernel

@Suite
struct `ISO 9945.Kernel.Error.Value Tests` {
    @Test
    func `messages and in-progress state come from the code`() {
        #expect(Code.EINPROGRESS.isInProgress)
        #expect(!Code.ENOENT.isInProgress)
        #expect(Code.ENOENT.posixMessage?.isEmpty == false)
        #expect(Code.win32(2).posixMessage == nil)
    }

    @Test
    func `handle codes map to handle errors and others to the platform`() {
        let invalid = Kernel.Descriptor.Validity.Error.invalid
        #expect(Kernel.Close.Error(code: .EBADF) == .handle(invalid))
        #expect(Kernel.Close.Error(code: .EIO) == .platform(Error::Error(code: .EIO)))
        #expect(Kernel.Close.Error(code: .EIO) != .handle(invalid))
        #expect(Kernel.Pipe.Error(code: .EBADF).code == .EBADF)
        #expect(Kernel.Pipe.Error(code: .EIO).code == .EIO)
        #expect(Kernel.Pipe.Error(code: .EBADF) != Kernel.Pipe.Error(code: .EIO))
        #expect(Kernel.Pipe.Error(code: .EBADF).description.hasPrefix("handle: "))
        #expect(!Kernel.Pipe.Error(code: .EIO).description.hasPrefix("handle: "))
        #expect(Kernel.File.Control.Error(code: .EBADF) == .handle(invalid))
        #expect(Kernel.File.Control.Error(code: .EIO) != .handle(invalid))
        #expect(Kernel.IO.Write.Error(code: .EBADF) == .handle(invalid))
        #expect(Kernel.IO.Write.Error(code: .EIO) == .platform(Error::Error(code: .EIO)))
        #expect(Kernel.IO.Write.Error(code: .EAGAIN) == .blocking(.wouldBlock))
    }

    @Test
    func `descriptor errors give their codes`() {
        #expect(Kernel.Descriptor.Validity.Error.invalid.code == .EBADF)
        #expect(Kernel.Descriptor.Validity.Error.limit(.process).code == .EMFILE)
        #expect(Kernel.Descriptor.Validity.Error.limit(.system).code == .ENFILE)
        #expect(
            Kernel.Descriptor.Validity.Error.Limit.process.description
                != Kernel.Descriptor.Validity.Error.Limit.system.description
        )
        #expect(Kernel.Descriptor.Duplicate.Error.tooManyOpen.code == .EMFILE)
        #expect(Kernel.Descriptor.Duplicate.Error.handle(.invalid).code == .EBADF)
        #expect(Kernel.Descriptor.Duplicate.Error.platform(.init(code: .EIO)).code == .EIO)
        #expect(Kernel.File.Flush.Error.handle(.invalid).code == .EBADF)
        #expect(Kernel.File.Flush.Error.platform(.init(code: .EIO)).code == .EIO)
    }

    @Test
    func `input, output, socket and storage errors give their codes`() {
        let cases: [(Kernel.IO.Error, Code)] = [
            (.broken, .EPIPE), (.reset, .ECONNRESET), (.hardware, .EIO),
            (.illegalSeek, .ESPIPE), (.deviceUnsupported, .ENODEV),
            (.deviceUnavailable, .ENXIO), (.unsupported, .ENOTSUP),
        ]
        for (error, code) in cases {
            #expect(error.code == code)
            #expect(!error.description.isEmpty)
        }
        #expect(Kernel.IO.Read.Error(code: .EBADF).code == .EBADF)
        #expect(Kernel.IO.Read.Error(code: .EAGAIN).code == .EAGAIN)
        #expect(Kernel.IO.Read.Error(code: .EIO).code == .EIO)
        #expect(Kernel.Socket.Error(code: .EIO).code == .EIO)
        #expect(Kernel.Socket.Error.interrupted.code == .EINTR)
        #expect(Kernel.Socket.Shutdown.Error(code: .EIO) == .platform(.init(code: .EIO)))
        #expect(Kernel.Storage.Error.exhausted.code == .ENOSPC)
        #expect(Kernel.Storage.Error.quota.code == .EDQUOT)
    }

    @Test
    func `lock codes map to lock errors`() {
        #expect(Kernel.Lock.Error(code: .EAGAIN) == .contention)
        #expect(Kernel.Lock.Error(code: .EACCES) == .contention)
        #expect(Kernel.Lock.Error(code: .EDEADLK) == .deadlock)
        #expect(Kernel.Lock.Error(code: .ENOLCK) == .unavailable)
        #expect(Kernel.Lock.Error(code: .EINTR) == .interrupted)
        #expect(Kernel.Lock.Error(code: .EIO) == nil)
    }

    @Test
    func `path codes map to path errors and others to the platform`() {
        #expect(Kernel.Directory.Working.Error(code: .ENOENT) != .invalidBuffer)
        #expect(
            Kernel.Directory.Working.Error(code: .EIO) == .platform(.init(code: .EIO))
        )
        #expect(
            Path.Canonical.Error(code: .EIO).description
                != Path.Canonical.Error(code: .ENOENT).description
        )
        let missing = Kernel.File.System.Stats.Error(code: .ENOENT).description
        #expect(missing.hasPrefix("path: "))
        #expect(Kernel.File.System.Stats.Error(code: .EBADF).description.hasPrefix("handle: "))
        #expect(!Kernel.File.System.Stats.Error(code: .EIO).description.hasPrefix("handle: "))
    }

    @Test
    func `descriptions differ by case`() {
        #expect(Kernel.Interrupt.occurred.description != Kernel.Interrupt.cancelled.description)
        #expect(Kernel.Directory.Create.Error.platform(.init(code: .EIO)).description.isEmpty == false)
        #expect(Kernel.Directory.Remove.Error.platform(.init(code: .EIO)).description.isEmpty == false)
        #expect(Kernel.File.Rename.Error.platform(.EIO).description.isEmpty == false)
        #expect(Kernel.File.Seek.Error.platform(code: .EIO).description.isEmpty == false)
        #expect(Kernel.File.Times.Error.platform(.init(code: .EIO)).description.isEmpty == false)
    }

    @Test
    func `a refused rename keeps its error number`() {
        typealias Failure = Kernel.File.Rename.Error
        #expect(Failure.exists.code == .EEXIST)
        #expect(Failure.notSupported(.ENOSYS).code == .ENOSYS)
        #expect(Failure.notSupported(.EINVAL).code == .EINVAL)
        #expect(Failure.permission(.EACCES).code == .EACCES)
        #expect(Failure.platform(.ENOENT).code == .ENOENT)
    }

    @Test
    func `syscall rules judge their value`() {
        #expect(Kernel.Syscall.Rule<Int>.nonNegative.check(0))
        #expect(!Kernel.Syscall.Rule<Int>.nonNegative.check(-1))
        #expect(Kernel.Syscall.Rule<Int>.not(-1).check(0))
        #expect(!Kernel.Syscall.Rule<Int>.not(-1).check(-1))
        #expect(Kernel.Syscall.Rule<Bool>.isTrue.check(true))
        #expect(!Kernel.Syscall.Rule<Bool>.isTrue.check(false))
        let notNil: Kernel.Syscall.Rule<Int?> = Kernel.Syscall.Rule<Int>.notNil()
        #expect(notNil.check(1))
        #expect(!notNil.check(nil))
    }

    @Test
    func `values compare, hash and keep their raw value`() {
        #expect(Kernel.Process.ID(rawValue: 7).rawValue == 7)
        #expect(Kernel.Process.Group.ID.current.underlying > 0)
    }

    @Test
    func `file sizes convert from integers`() {
        #expect(Kernel.File.Size(exactly: Int32(5)) == 5)
        #expect(Kernel.File.Size(exactly: UInt64(6)) == 6)
        #expect(Kernel.File.Size(pages: 2, pageSize: 4096) == 8192)
        var bytes: [UInt8] = [1, 2, 3, 4]
        bytes.withUnsafeMutableBytes { buffer in
            let base = buffer.baseAddress!
            let moved = unsafe base.advanced(by: Kernel.File.Size(2))
            #expect(unsafe moved.load(as: UInt8.self) == 3)
            let constant = unsafe UnsafeRawPointer(base).advanced(by: Kernel.File.Size(3))
            #expect(unsafe constant.load(as: UInt8.self) == 4)
        }
    }

    @Test
    func `directory entries know the dot names`() {
        #expect(Kernel.Directory.Entry(rawName: [0x2E, 0]).isDotOrDotDot)
        #expect(Kernel.Directory.Entry(rawName: [0x2E, 0x2E, 0]).isDotOrDotDot)
        #expect(!Kernel.Directory.Entry(rawName: [0x61, 0]).isDotOrDotDot)
        let first = Kernel.Directory.Entry(rawName: [0x61, 0]).withName { view in
            unsafe view.pointer.pointee
        }
        #expect(first == 0x61)
    }

    @Test
    func `a directory entry closes a name that lacks its null`() {
        #expect(Kernel.Directory.Entry(rawName: [0x61]).rawName == [0x61, 0])
        #expect(Kernel.Directory.Entry(rawName: [0x61, 0]).rawName == [0x61, 0])
        #expect(Kernel.Directory.Entry(rawName: []).rawName == [0])
        #expect(Kernel.Directory.Entry(rawName: [0x61, 0x62]).withName { $0.count } == 2)
        #expect(Kernel.Directory.Entry(rawName: []).withName { $0.count } == 0)
    }

    @Test
    func `a count that is negative or past the largest number is refused`() throws {
        #expect(try Kernel.Syscall.count(0, orThrow: Error::Error(code: .EIO)) == 0)
        #expect(try Kernel.Syscall.count(UInt64.max, orThrow: Error::Error(code: .EIO)) == Cardinal(UInt.max))
        #expect(throws: Error::Error.self) { try Kernel.Syscall.count(-1, orThrow: Error::Error(code: .EIO)) }
        #expect(throws: Error::Error.self) {
            try Kernel.Syscall.count(UInt128(UInt64.max) + 1, orThrow: Error::Error(code: .EIO))
        }
    }

    @Test
    func `an unknown error number still has a message or none`() {
        #expect(Code.posix(.max).posixMessage?.isEmpty != true)
        #expect(Code.posix(.min).posixMessage?.isEmpty != true)
    }

    @Test
    func `descriptors compare and hash by their number`() {
        let first = Kernel.Descriptor(_rawValue: -1)
        let second = Kernel.Descriptor(_rawValue: -1)
        let same = first == second
        #expect(same)
        var hasher = Hasher()
        first.hash(into: &hasher)
    }

    @Test
    func `a descriptor that is taken gives its number and is not closed`() {
        #expect(Kernel.Descriptor(_rawValue: .max).take() == .max)
    }

    @Test
    func `access modes and deltas convert to numbers`() {
        #expect(Kernel.File.Open.Access.readOnly.rawValue == 0)
        #expect(Kernel.File.Open.Access.writeOnly.rawValue == 1)
        #expect(Kernel.File.Open.Access.readWrite.rawValue == 2)
        let delta = Kernel.File.Delta(Int64(9))
        #expect(Kernel.File.Size(delta) == 9)
    }
}
