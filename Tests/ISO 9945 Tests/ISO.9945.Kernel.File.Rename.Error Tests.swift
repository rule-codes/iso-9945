#if !os(Windows)
    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.File.Rename.Error Tests` {
        private typealias Failure = ISO.`9945`.Kernel.File.Rename.Error

        private static let cases: [(Failure, Int32, Swift.String)] = [
            (.exists, EEXIST, "rename failed: destination exists")
        ]

        @Test
        func `each case has its error number and says what went wrong`() {
            for (error, number, text) in Self.cases {
                #expect(error.code == .posix(number))
                #expect(error.description == text)
            }
        }

        @Test
        func `a refusal says its error number`() {
            let code = Error::Error.Code.posix(EPERM)
            #expect(Failure.notSupported(code).description == "rename operation not supported (\(code))")
            #expect(Failure.permission(code).description == "rename permission denied (\(code))")
            #expect(Failure.platform(code).description == "rename failed (\(code))")
        }
    }
#endif
