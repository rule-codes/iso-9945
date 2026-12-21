#if File
    public import String
    internal import ISO_9945_C_Library

    extension Path.Canonical {

        public static func withCanonicalBytes<R: ~Copyable>(
            _ path: borrowing Path.Borrowed,
            _ body: (Swift::Span<Path.Char>) -> R
        ) throws(Path.Canonical.Error) -> R {
            try unsafe path.withUnsafePointer { cString throws(Path.Canonical.Error) in
                let unsafePath = unsafe UnsafePointer<CChar>(cString)

                let result = unsafe ISO_9945_C_Library::realpath(unsafePath, nil)

                guard let result = unsafe result else {
                    throw .current()
                }

                defer { unsafe free(result) }

                var length = 0
                while (unsafe result[length]) != 0 {
                    length += 1
                }

                let u8Ptr = unsafe UnsafePointer<UInt8>(result)
                let span = unsafe Span(_unsafeStart: u8Ptr, count: length)
                return body(span)
            }
        }

        public static func withCanonical<R: ~Copyable>(
            _ path: borrowing Path.Borrowed,
            _ body: (borrowing String.Borrowed) -> R
        ) throws(Path.Canonical.Error) -> R {
            try unsafe path.withUnsafePointer { cString throws(Path.Canonical.Error) in
                let unsafePath = unsafe UnsafePointer<CChar>(cString)

                let result = unsafe ISO_9945_C_Library::realpath(unsafePath, nil)

                guard let result = unsafe result else {
                    throw .current()
                }

                defer { unsafe free(result) }

                let u8Ptr = unsafe UnsafePointer<UInt8>(result)
                let view = unsafe String.Borrowed(u8Ptr, count: String.count(of: u8Ptr))
                return body(view)
            }
        }

        public static func canonicalize(
            _ path: borrowing Path.Borrowed
        ) throws(Path.Canonical.Error) -> String {
            try withCanonical(path) { view in
                String(copying: view)
            }
        }
    }

    extension Path.Canonical.Error {

        static func current() -> Path.Canonical.Error {
            let e = errno
            let code = Error::Error.Code.posix(e)
            if let pathError = Path.Resolution.Error(code: code) {
                return .path(pathError)
            }
            return .platform(Error::Error(code: code))
        }
    }
#endif
