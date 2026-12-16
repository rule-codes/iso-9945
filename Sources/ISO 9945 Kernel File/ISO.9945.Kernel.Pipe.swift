#if File
    @_spi(Syscall) import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    #if os(Linux)
        internal import ISO_9945_Shims
    #endif

    extension ISO.`9945`.Kernel.Pipe {

        public typealias Descriptors = Tagged<
            ISO.`9945`.Kernel.Pipe, Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor>
        >
    }

    extension Tagged
    where
        Tag == ISO.`9945`.Kernel.Pipe,
        Underlying == Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor>
    {

        public var read: ISO.`9945`.Kernel.Descriptor {
            @inlinable _read { yield underlying.first }
        }

        public var write: ISO.`9945`.Kernel.Descriptor {
            @inlinable _read { yield underlying.second }
        }

        @inlinable
        package init(
            read: consuming ISO.`9945`.Kernel.Descriptor,
            write: consuming ISO.`9945`.Kernel.Descriptor
        ) {
            self.init(_unchecked: Pair(read, write))
        }
    }

    extension ISO.`9945`.Kernel.Pipe {

        public static func pipe() throws(Error) -> Descriptors {
            var fds: (Int32, Int32) = (0, 0)

            let result = withUnsafeMutablePointer(to: &fds) { ptr in
                unsafe ptr.withMemoryRebound(to: Int32.self, capacity: 2) { fdPtr in
                    #if canImport(Darwin)
                        unsafe Darwin.pipe(fdPtr)
                    #elseif os(Linux)
                        unsafe iso9945_pipe_close_on_exec(fdPtr)
                    #endif
                }
            }

            guard result == 0 else {
                throw Error.current()
            }

            #if canImport(Darwin)
                guard fcntl(fds.0, F_SETFD, FD_CLOEXEC) == 0, fcntl(fds.1, F_SETFD, FD_CLOEXEC) == 0 else {
                    let error = Error.current()
                    _ = Darwin.close(fds.0)
                    _ = Darwin.close(fds.1)
                    throw error
                }
            #endif

            return Descriptors(
                read: ISO.`9945`.Kernel.Descriptor(_rawValue: fds.0),
                write: ISO.`9945`.Kernel.Descriptor(_rawValue: fds.1)
            )
        }

    }

    extension ISO.`9945`.Kernel.Pipe.Error {

        internal static func current() -> Self {
            let code = Error::Error.Code.captureErrno()
            if let handleError = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
                return .handle(handleError)
            }
            return .platform(Error::Error(code: code))
        }
    }
#endif
