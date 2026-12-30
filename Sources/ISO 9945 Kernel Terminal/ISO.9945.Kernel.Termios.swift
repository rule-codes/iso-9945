#if Terminal
    @_spi(Syscall) import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Termios.Attributes {

        @_spi(Syscall)
        public static func get(fd: Int32) throws(Error::Error) -> Self {
            var t = termios()
            let result = unsafe tcgetattr(fd, &t)
            guard result == 0 else {
                throw Error::Error.current(operation: "tcgetattr")
            }

            return Self(t)
        }
    }

    extension ISO.`9945`.Kernel.Termios.Attributes {

        public static func set(
            _ attributes: Self,
            fd: Int32,
            action: Action = .now
        ) throws(Error::Error) {
            var t = termios(attributes)
            let result = unsafe tcsetattr(fd, Int32(action), &t)
            guard result == 0 else {
                throw Error::Error.current(operation: "tcsetattr")
            }
        }
    }

    extension ISO.`9945`.Kernel.Termios.Attributes {

        public static func get(
            _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
        ) throws(Error::Error) -> Self {
            try get(fd: descriptor._rawValue)
        }

        public static func set(
            _ attributes: Self,
            on descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
            action: Action = .now
        ) throws(Error::Error) {
            try set(attributes, fd: descriptor._rawValue, action: action)
        }
    }

    extension ISO.`9945`.Kernel.Termios.Attributes.Action {

        public static let now = Self(_rawValue: TCSANOW)

        public static let drain = Self(_rawValue: TCSADRAIN)

        public static let flush = Self(_rawValue: TCSAFLUSH)
    }

    extension ISO.`9945`.Kernel.Termios.Attributes {

        public func withRaw() -> Self {
            var t = termios(self)

            t.c_iflag &= ~tcflag_t(truncatingIfNeeded: BRKINT | ICRNL | INPCK | ISTRIP | IXON)

            t.c_oflag &= ~tcflag_t(truncatingIfNeeded: OPOST)

            t.c_cflag &= ~tcflag_t(truncatingIfNeeded: CSIZE | PARENB)
            t.c_cflag |= tcflag_t(truncatingIfNeeded: CS8)

            t.c_lflag &= ~tcflag_t(truncatingIfNeeded: ECHO | ECHONL | ICANON | ISIG | IEXTEN)

            withUnsafeMutableBytes(of: &t.c_cc) { characters in
                for index in characters.indices {
                    switch index {
                    case Int(VMIN): unsafe characters[index] = 1
                    case Int(VTIME): unsafe characters[index] = 0
                    default: break
                    }
                }
            }

            return Self(t)
        }
    }

    extension ISO.`9945`.Kernel.Termios.Attributes {

        private init(_ native: termios) {
            self.init()
            unsafe withUnsafeMutableStorageBytes { storage in
                withUnsafeBytes(of: native) { source in
                    unsafe storage.copyBytes(from: source.prefix(storage.count))
                }
            }
        }
    }

    extension termios {

        fileprivate init(_ attributes: ISO.`9945`.Kernel.Termios.Attributes) {
            self.init()
            withUnsafeMutableBytes(of: &self) { native in
                unsafe attributes.withUnsafeStorageBytes { storage in
                    unsafe native.copyBytes(from: storage.prefix(native.count))
                }
            }
        }
    }

    extension ISO.`9945`.Kernel {

        public enum Termios: Sendable {}
    }
#endif
