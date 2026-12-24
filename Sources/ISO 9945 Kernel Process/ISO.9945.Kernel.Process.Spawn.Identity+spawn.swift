internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process.Spawn {

    @unsafe
    public static func spawn(
        path: UnsafePointer<Path.Char>,
        argv: UnsafePointer<UnsafePointer<Path.Char>?>,
        envp: UnsafePointer<UnsafePointer<Path.Char>?>?,
        actions: borrowing Actions,
        isolation: Isolation = .inherited,
        group: ISO.`9945`.Kernel.Process.Group.Target? = nil,
        session: Session = .inherited,
        quality: UInt32? = nil,
        identity: Identity
    ) throws(Failure) -> ISO.`9945`.Kernel.Process.ID {
        guard identity != Identity() else {
            do throws(ISO.`9945`.Kernel.Process.Error) {
                return try unsafe spawn(
                    path: path,
                    argv: argv,
                    envp: envp,
                    actions: actions,
                    isolation: isolation,
                    group: group,
                    session: session,
                    quality: quality
                )
            } catch {
                throw Failure(step: .execute, code: error.code)
            }
        }

        guard quality == nil else { throw Failure(step: .quality, code: .posix(ENOTSUP)) }

        let pathCChar = unsafe UnsafePointer<CChar>(path)
        let argvCChar = unsafe UnsafeRawPointer(argv).assumingMemoryBound(
            to: UnsafePointer<CChar>?.self
        )
        let envpCChar = unsafe envp.map {
            unsafe UnsafeRawPointer($0).assumingMemoryBound(to: UnsafePointer<CChar>?.self)
        }

        let leader: pid_t? =
            switch group {
            case .none: nil
            case .same: 0
            case .id(let id): id.underlying
            }

        let supplementary: [gid_t] = identity.supplementary?.map(\.underlying) ?? []
        var pid: pid_t = 0
        var step: Int32 = 0
        let rc = withUnsafePointer(to: identity.user?.underlying ?? 0) { user in
            withUnsafePointer(to: identity.group?.underlying ?? 0) { gid in
                supplementary.withUnsafeBufferPointer { groups in
                    unsafe swift_spawn_forked(
                        &pid,
                        pathCChar,
                        actions._handle,
                        isolation == .isolated ? 1 : 0,
                        session == .new ? 1 : 0,
                        leader == nil ? 0 : 1,
                        leader ?? 0,
                        identity.user == nil ? nil : user,
                        identity.group == nil ? nil : gid,
                        identity.supplementary == nil ? -1 : Int32(clamping: groups.count),
                        groups.baseAddress,
                        argvCChar,
                        envpCChar,
                        &step
                    )
                }
            }
        }

        guard rc == 0 else {
            throw Failure(step: Step(step), code: .posix(rc))
        }

        return ISO.`9945`.Kernel.Process.ID(pid)
    }
}
