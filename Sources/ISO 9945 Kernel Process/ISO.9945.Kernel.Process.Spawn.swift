internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process {

    public enum Spawn {}
}

extension ISO.`9945`.Kernel.Process.Spawn {

    @unsafe
    @_spi(Syscall)
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func spawn(
        path: UnsafePointer<CChar>,
        argv: UnsafePointer<UnsafePointer<CChar>?>,
        envp: UnsafePointer<UnsafePointer<CChar>?>
    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID {
        var pid: pid_t = 0

        let rc = unsafe swift_posix_spawn(
            &pid,
            path,
            nil,
            nil,
            argv,
            envp
        )

        guard rc == 0 else {
            throw .spawn(.posix(rc))
        }

        return ISO.`9945`.Kernel.Process.ID(pid)
    }

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func spawn(
        path: UnsafePointer<Path.Char>,
        argv: UnsafePointer<UnsafePointer<Path.Char>?>,
        envp: UnsafePointer<UnsafePointer<Path.Char>?>
    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID {

        let pathCChar = unsafe UnsafePointer<CChar>(path)
        let argvCChar = unsafe UnsafeRawPointer(argv).assumingMemoryBound(
            to: UnsafePointer<CChar>?.self
        )
        let envpCChar = unsafe UnsafeRawPointer(envp).assumingMemoryBound(
            to: UnsafePointer<CChar>?.self
        )

        return try unsafe spawn(path: pathCChar, argv: argvCChar, envp: envpCChar)
    }

    @unsafe
    @_spi(Syscall)
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func spawn(
        path: UnsafePointer<CChar>,
        argv: UnsafePointer<UnsafePointer<CChar>?>,
        envp: UnsafePointer<UnsafePointer<CChar>?>?,
        actions: borrowing Actions,
        isolation: Isolation = .inherited,
        group: ISO.`9945`.Kernel.Process.Group.Target? = nil
    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID {
        var pid: pid_t = 0

        let leader: pid_t? =
            switch group {
            case .none: nil
            case .same: 0
            case .id(let id): id.underlying
            }

        let rc =
            isolation == .isolated || leader != nil
            ? unsafe swift_posix_spawn_attributed(
                &pid,
                path,
                actions._handle,
                isolation == .isolated ? 1 : 0,
                leader == nil ? 0 : 1,
                leader ?? 0,
                argv,
                envp
            )
            : unsafe swift_posix_spawn(&pid, path, actions._handle, nil, argv, envp)

        guard rc == 0 else {
            throw .spawn(.posix(rc))
        }

        return ISO.`9945`.Kernel.Process.ID(pid)
    }

    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func spawn(
        path: UnsafePointer<Path.Char>,
        argv: UnsafePointer<UnsafePointer<Path.Char>?>,
        envp: UnsafePointer<UnsafePointer<Path.Char>?>?,
        actions: borrowing Actions,
        isolation: Isolation = .inherited,
        group: ISO.`9945`.Kernel.Process.Group.Target? = nil
    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID {
        let pathCChar = unsafe UnsafePointer<CChar>(path)
        let argvCChar = unsafe UnsafeRawPointer(argv).assumingMemoryBound(
            to: UnsafePointer<CChar>?.self
        )
        let envpCChar = unsafe envp.map {
            unsafe UnsafeRawPointer($0).assumingMemoryBound(to: UnsafePointer<CChar>?.self)
        }

        return try unsafe spawn(
            path: pathCChar,
            argv: argvCChar,
            envp: envpCChar,
            actions: actions,
            isolation: isolation,
            group: group
        )
    }
}

extension ISO.`9945`.Kernel.Process.Spawn {
}
