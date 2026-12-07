#if File
    @_spi(Syscall) import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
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
                    #elseif canImport(Musl)
                        unsafe Musl.pipe(fdPtr)
                    #elseif canImport(Glibc)
                        unsafe Glibc.pipe(fdPtr)
                    #endif
                }
            }

            guard result == 0 else {
                throw Error.current()
            }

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
