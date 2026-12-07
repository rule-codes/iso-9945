#if File
    @_spi(Syscall) import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.File.Open {

        public static func open(
            path: borrowing Path.Borrowed,
            mode: ISO.`9945`.Kernel.File.Open.Mode,
            permissions: ISO.`9945`.Kernel.File.Permissions,
            options: ISO.`9945`.Kernel.File.Open.Options
        ) throws(ISO.`9945`.Kernel.File.Open.Error) -> ISO.`9945`.Kernel.Descriptor {
            try unsafe path.withUnsafePointer { cString throws(ISO.`9945`.Kernel.File.Open.Error) in
                try unsafe _open(
                    unsafePath: cString,
                    mode: mode,
                    permissions: permissions,
                    options: options
                )
            }
        }

        @usableFromInline
        internal static func _open(
            unsafePath: UnsafePointer<Path.Char>,
            mode: ISO.`9945`.Kernel.File.Open.Mode,
            permissions: ISO.`9945`.Kernel.File.Permissions,
            options: ISO.`9945`.Kernel.File.Open.Options
        ) throws(ISO.`9945`.Kernel.File.Open.Error) -> ISO.`9945`.Kernel.Descriptor {
            let cPath = unsafe UnsafePointer<CChar>(unsafePath)

            guard mode.read || mode.write else {
                throw .platform(Error::Error(code: .posix(EINVAL)))
            }
            let accessMode: Int32 =
                switch (mode.read, mode.write) {
                case (true, false): O_RDONLY
                case (false, true): O_WRONLY
                case (true, true): O_RDWR
                case (false, false): O_RDONLY
                }

            #if canImport(Darwin)
                let flags = accessMode | Int32(options)

                let fd = unsafe Darwin.open(cPath, flags, mode_t(permissions.rawValue))
                guard fd >= 0 else {
                    throw ISO.`9945`.Kernel.File.Open.Error.current()
                }
            #elseif canImport(Musl)
                let flags = accessMode | Int32(options)
                let fd = unsafe Musl.open(cPath, flags, mode_t(permissions.rawValue))
                guard fd >= 0 else {
                    throw ISO.`9945`.Kernel.File.Open.Error.current()
                }
            #elseif canImport(Glibc)
                let flags = accessMode | Int32(options)
                let fd = unsafe Glibc.open(cPath, flags, mode_t(permissions.rawValue))
                guard fd >= 0 else {
                    throw ISO.`9945`.Kernel.File.Open.Error.current()
                }
            #endif

            return ISO.`9945`.Kernel.Descriptor(_rawValue: fd)
        }
    }

    extension ISO.`9945`.Kernel.File.Open.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: .posix(errno))
        }
    }
#endif
