#if Directory
    #if canImport(Darwin)
        internal import Darwin
    #elseif canImport(Glibc)
        internal import Glibc
    #elseif canImport(Musl)
        internal import Musl
    #endif

    extension ISO.`9945`.Kernel.Directory.Working {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
        public static func current(
            into buffer: UnsafeMutableBufferPointer<CChar>
        ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> Cardinal {
            guard let base = buffer.baseAddress, buffer.count > 0 else {
                throw .invalidBuffer
            }

            #if canImport(Darwin)
                let result = unsafe Darwin.getcwd(base, buffer.count)
            #elseif canImport(Musl)
                let result = unsafe Musl.getcwd(base, buffer.count)
            #elseif canImport(Glibc)
                let result = unsafe Glibc.getcwd(base, buffer.count)
            #endif

            guard unsafe (result != nil) else {
                throw ISO.`9945`.Kernel.Directory.Working.Error.current()
            }

            var length = 0
            while length < buffer.count && (unsafe base[length]) != 0 {
                length += 1
            }

            return Cardinal(UInt(length))
        }
    }

    extension ISO.`9945`.Kernel.Directory.Working {

        public static func withCurrentBytes<R: ~Copyable>(
            _ body: (Swift::Span<Path.Char>) -> R
        ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {

            var capacity = 4096
            let maxCapacity = 1 << 20

            while true {
                var result: R? = nil
                var thrown: ISO.`9945`.Kernel.Directory.Working.Error? = nil
                var rangeExceeded = false

                Swift::withUnsafeTemporaryAllocation(of: CChar.self, capacity: capacity) {
                    buffer in
                    guard let base = buffer.baseAddress, buffer.count > 0 else {
                        thrown = .invalidBuffer
                        return
                    }

                    #if canImport(Darwin)
                        let cwdResult = unsafe Darwin.getcwd(base, buffer.count)
                    #elseif canImport(Musl)
                        let cwdResult = unsafe Musl.getcwd(base, buffer.count)
                    #elseif canImport(Glibc)
                        let cwdResult = unsafe Glibc.getcwd(base, buffer.count)
                    #endif

                    guard unsafe (cwdResult != nil) else {
                        let code = Error::Error.Code.captureErrno()
                        if case .posix(ERANGE) = code, capacity < maxCapacity {
                            rangeExceeded = true
                            return
                        }
                        thrown = ISO.`9945`.Kernel.Directory.Working.Error.current(code: code)
                        return
                    }

                    var length = 0
                    while length < buffer.count && (unsafe base[length]) != 0 {
                        length += 1
                    }

                    let u8Ptr = unsafe UnsafePointer<UInt8>(base)
                    let span = unsafe Span(_unsafeStart: u8Ptr, count: length)
                    result = body(span)
                }

                if rangeExceeded {
                    capacity *= 2
                    continue
                }
                if let thrown { throw thrown }
                // swift-format-ignore: NeverForceUnwrap
                return result!
            }
        }

        public static func withCurrent<R: ~Copyable>(
            _ body: (borrowing String.Borrowed) -> R
        ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {

            var capacity = 4096
            let maxCapacity = 1 << 20

            while true {
                var result: R? = nil
                var thrown: ISO.`9945`.Kernel.Directory.Working.Error? = nil
                var rangeExceeded = false

                Swift::withUnsafeTemporaryAllocation(of: CChar.self, capacity: capacity) {
                    buffer in
                    guard let base = buffer.baseAddress, buffer.count > 0 else {
                        thrown = .invalidBuffer
                        return
                    }

                    #if canImport(Darwin)
                        let cwdResult = unsafe Darwin.getcwd(base, buffer.count)
                    #elseif canImport(Musl)
                        let cwdResult = unsafe Musl.getcwd(base, buffer.count)
                    #elseif canImport(Glibc)
                        let cwdResult = unsafe Glibc.getcwd(base, buffer.count)
                    #endif

                    guard unsafe (cwdResult != nil) else {
                        let code = Error::Error.Code.captureErrno()
                        if case .posix(ERANGE) = code, capacity < maxCapacity {
                            rangeExceeded = true
                            return
                        }
                        thrown = ISO.`9945`.Kernel.Directory.Working.Error.current(code: code)
                        return
                    }

                    let u8Ptr = unsafe UnsafePointer<UInt8>(base)
                    let view = unsafe String.Borrowed(u8Ptr, count: String.count(of: u8Ptr))
                    result = body(view)
                }

                if rangeExceeded {
                    capacity *= 2
                    continue
                }
                if let thrown { throw thrown }
                // swift-format-ignore: NeverForceUnwrap
                return result!
            }
        }

        public static func current() throws(Error) -> String {
            try withCurrent { view in
                String(copying: view)
            }
        }
    }

    extension ISO.`9945`.Kernel.Directory.Working.Error {

        internal static func current(code: Error::Error.Code) -> Self {
            if let pathError = Path.Resolution.Error(code: code) {
                return .path(pathError)
            }
            return .platform(Error::Error(code: code))
        }

        internal static func current() -> Self {
            current(code: Error::Error.Code.captureErrno())
        }
    }
#endif
