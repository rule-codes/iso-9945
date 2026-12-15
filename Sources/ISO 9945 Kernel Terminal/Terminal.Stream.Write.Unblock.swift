#if Terminal
    @_spi(Syscall) import ISO_9945

    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension Terminal.Stream.Write {

        public func unblock() throws(Error::Error) {
            let descriptor = Int32(stream)
            let flags = fcntl(descriptor, F_GETFL)
            guard flags >= 0 else { throw Error::Error.current(operation: "fcntl F_GETFL") }
            guard fcntl(descriptor, F_SETFL, flags | O_NONBLOCK) >= 0 else {
                throw Error::Error.current(operation: "fcntl F_SETFL")
            }
        }
    }
#endif
