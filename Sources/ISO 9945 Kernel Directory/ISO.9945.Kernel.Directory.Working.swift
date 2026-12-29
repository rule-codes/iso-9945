#if Directory
    public import String
    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Directory.Working {

        @unsafe
        public static func current(
            into buffer: UnsafeMutableBufferPointer<CChar>
        ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> Cardinal {
            guard let base = buffer.baseAddress, buffer.count > 0 else {
                throw .invalidBuffer
            }

            let result = unsafe ISO_9945_C_Library::getcwd(base, buffer.count)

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
            try unsafe withPath { path in
                var length = 0
                while unsafe (path[length] != 0) {
                    length += 1
                }
                return unsafe body(Span(_unsafeStart: path, count: length))
            }
        }

        public static func withCurrent<R: ~Copyable>(
            _ body: (borrowing String.Borrowed) -> R
        ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
            try unsafe withPath { path in
                unsafe body(String.Borrowed(path))
            }
        }

        internal static func withPath<R: ~Copyable>(
            capacity: Int = 1024,
            limit: Int = 1 << 20,
            _ body: (UnsafePointer<UInt8>) -> R
        ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
            var capacity = max(capacity, 1)
            while true {
                let answer = Swift::withUnsafeTemporaryAllocation(of: CChar.self, capacity: capacity) {
                    buffer -> Swift::Result<R, Error::Error> in
                    guard let path = unsafe ISO_9945_C_Library::getcwd(buffer.baseAddress, buffer.count) else {
                        return .failure(Error::Error(code: .captureErrno()))
                    }
                    return unsafe .success(body(UnsafePointer<UInt8>(UnsafePointer(path))))
                }
                switch consume answer {
                case .success(let value):
                    return value

                case .failure(let error):
                    guard error.code == .posix(ERANGE), capacity < limit else {
                        throw .current(code: error.code)
                    }
                }
                capacity = max(capacity &* 2, 1)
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
