internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process {

    public enum Spawn {}
}

extension ISO.`9945`.Kernel.Process.Spawn {

    @unsafe
    @_spi(Syscall)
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

        try check(rc)

        return ISO.`9945`.Kernel.Process.ID(pid)
    }

    @unsafe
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
    public static func spawn(
        path: UnsafePointer<CChar>,
        argv: UnsafePointer<UnsafePointer<CChar>?>,
        envp: UnsafePointer<UnsafePointer<CChar>?>?,
        actions: borrowing Actions,
        isolation: Isolation = .inherited,
        group: ISO.`9945`.Kernel.Process.Group.Target? = nil,
        session: Session = .inherited,
        quality: UInt32? = nil
    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID {
        var pid: pid_t = 0

        let leader: pid_t? =
            switch group {
            case .none: nil
            case .same: 0
            case .id(let id): id.underlying
            }

        let rc =
            isolation == .isolated || leader != nil || session == .new || quality != nil
            ? unsafe swift_posix_spawn_attributed(
                &pid,
                path,
                actions._handle,
                isolation == .isolated ? 1 : 0,
                leader == nil ? 0 : 1,
                leader ?? 0,
                session == .new ? 1 : 0,
                quality ?? 0,
                argv,
                envp
            )
            : unsafe swift_posix_spawn(&pid, path, actions._handle, nil, argv, envp)

        try check(rc)

        return ISO.`9945`.Kernel.Process.ID(pid)
    }

    @unsafe
    public static func spawn(
        path: UnsafePointer<Path.Char>,
        argv: UnsafePointer<UnsafePointer<Path.Char>?>,
        envp: UnsafePointer<UnsafePointer<Path.Char>?>?,
        actions: borrowing Actions,
        isolation: Isolation = .inherited,
        group: ISO.`9945`.Kernel.Process.Group.Target? = nil,
        session: Session = .inherited,
        quality: UInt32? = nil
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
            group: group,
            session: session,
            quality: quality
        )
    }
}

extension ISO.`9945`.Kernel.Process.Spawn {

    internal static func check(_ code: Int32) throws(ISO.`9945`.Kernel.Process.Error) {
        guard code == 0 else { throw .spawn(.posix(code)) }
    }
}
