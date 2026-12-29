internal import ISO_9945_C_Library
internal import ISO_9945_Process_Shims

extension ISO.`9945`.Kernel.Process.Spawn {

    @safe
    public struct Actions: ~Copyable {

        @usableFromInline
        internal let _handle: UnsafeMutableRawPointer

        public init() throws(ISO.`9945`.Kernel.Process.Error) {
            var result: Int32 = 0
            guard let raw = unsafe swift_posix_spawn_file_actions_init(&result) else {
                throw .spawn(.posix(result))
            }
            unsafe self._handle = raw
        }

        deinit {
            _ = unsafe swift_posix_spawn_file_actions_destroy(_handle)
        }
    }
}

extension ISO.`9945`.Kernel.Process.Spawn.Actions {

    public mutating func add(
        dup2 source: borrowing ISO.`9945`.Kernel.Descriptor,
        to target: Target
    ) throws(ISO.`9945`.Kernel.Process.Error) {
        let rc = unsafe swift_posix_spawn_file_actions_adddup2(
            _handle,
            source._raw,
            target._raw
        )
        try ISO.`9945`.Kernel.Process.Spawn.check(rc)
    }

    public mutating func add(
        close target: Target
    ) throws(ISO.`9945`.Kernel.Process.Error) {
        let rc = unsafe swift_posix_spawn_file_actions_addclose(
            _handle,
            target._raw
        )
        try ISO.`9945`.Kernel.Process.Spawn.check(rc)
    }

    @unsafe
    public mutating func add(
        chdir path: UnsafePointer<Path.Char>
    ) throws(ISO.`9945`.Kernel.Process.Error) {
        let pathCChar = unsafe UnsafePointer<CChar>(path)
        let rc = unsafe swift_posix_spawn_file_actions_addchdir(
            _handle,
            pathCChar
        )
        try ISO.`9945`.Kernel.Process.Spawn.check(rc)
    }

    @unsafe
    public mutating func add(
        open target: Target,
        path: UnsafePointer<Path.Char>,
        flags: Int32,
        mode: UInt32
    ) throws(ISO.`9945`.Kernel.Process.Error) {
        let pathCChar = unsafe UnsafePointer<CChar>(path)
        let rc = unsafe swift_posix_spawn_file_actions_addopen(
            _handle,
            target._raw,
            pathCChar,
            flags,
            mode_t(truncatingIfNeeded: mode)
        )
        try ISO.`9945`.Kernel.Process.Spawn.check(rc)
    }
}

extension ISO.`9945`.Kernel.Process.Spawn.Actions {

    public mutating func isolate() throws(ISO.`9945`.Kernel.Process.Error) -> Bool {
        try Self.isolated(unsafe swift_posix_spawn_file_actions_isolate(_handle))
    }

    internal static func isolated(_ code: Int32) throws(ISO.`9945`.Kernel.Process.Error) -> Bool {
        if code == ENOTSUP { return false }
        try ISO.`9945`.Kernel.Process.Spawn.check(code)
        return true
    }
}
