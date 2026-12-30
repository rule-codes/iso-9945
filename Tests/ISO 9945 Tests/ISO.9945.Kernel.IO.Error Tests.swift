#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    extension `ISO.9945.Kernel.IO.Error Tests` {
        @Suite
        struct Cases {
            private typealias Failure = ISO.`9945`.Kernel.IO.Error

            private static let cases: [(Failure, Int32, Swift.String)] = [
                (.broken, EPIPE, "broken pipe"),
                (.reset, ECONNRESET, "connection reset"),
                (.hardware, EIO, "I/O error"),
                (.illegalSeek, ESPIPE, "illegal seek"),
                (.deviceUnsupported, ENODEV, "operation not supported by device"),
                (.deviceUnavailable, ENXIO, "device unavailable"),
                (.unsupported, ENOTSUP, "operation not supported"),
            ]

            @Test
            func `each case has its error number and says what went wrong`() {
                for (error, number, text) in Self.cases {
                    #expect(error.code == .posix(number))
                    #expect(error.description == text)
                }
            }

            @Test
            func `each error number of input and output gives its case`() {
                for (error, number, _) in Self.cases { #expect(Failure(code: .posix(number)) == error) }
                #expect(Failure(code: .posix(EINTR)) == nil)
            }
        }
    }
#endif
