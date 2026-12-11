@_spi(Syscall) import ISO_9945
import Memory

#if canImport(Darwin)
    internal import Darwin
    internal import ISO_9945_Shims
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension Memory.Shared {

    @_spi(Syscall) @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func shm_open(
        name: UnsafePointer<CChar>,
        access: Memory.Shared.Access,
        permissions: ISO.`9945`.Kernel.File.Permissions = .ownerReadWrite,
        options: Memory.Shared.Options = []
    ) throws(Memory.Shared.Error) -> Int32 {

        guard access.read || access.write else {
            throw .open(.posix(EINVAL))
        }
        let accessMode: Int32 =
            switch (access.read, access.write) {
            case (true, false): O_RDONLY
            case (false, true): O_WRONLY
            case (true, true): O_RDWR
            case (false, false): O_RDONLY
            }

        var flags = accessMode
        if options.contains(.create) { flags |= O_CREAT }
        if options.contains(.exclusive) { flags |= O_EXCL }
        if options.contains(.truncate) { flags |= O_TRUNC }

        #if canImport(Darwin)

            let fd = unsafe iso9945_shm_open(name, flags, mode_t(UInt16(permissions)))
        #elseif canImport(Glibc)

            let fd = unsafe Glibc.shm_open(name, flags, mode_t(permissions.rawValue))
        #elseif canImport(Musl)
            let fd = unsafe Musl.shm_open(name, flags, mode_t(permissions.rawValue))
        #endif

        guard fd >= 0 else {
            throw .open(Error::Error.Code.captureErrno())
        }
        return fd
    }

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func open(
        name: UnsafePointer<CChar>,
        access: Memory.Shared.Access,
        permissions: ISO.`9945`.Kernel.File.Permissions = .ownerReadWrite,
        options: Memory.Shared.Options = []
    ) throws(Memory.Shared.Error) -> ISO.`9945`.Kernel.Descriptor {
        let fd = try unsafe shm_open(
            name: name,
            access: access,
            permissions: permissions,
            options: options
        )
        return ISO.`9945`.Kernel.Descriptor(_rawValue: fd)
    }

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func unlink(name: UnsafePointer<CChar>) throws(Memory.Shared.Error) {
        guard unsafe shm_unlink(name) == 0 else {
            throw .unlink(Error::Error.Code.captureErrno())
        }
    }
}
