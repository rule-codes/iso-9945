#if Environment
    import Error
    import ISO_9945_Kernel_Test_Support
    import Testing

    import ISO_9945_C_Library

    @testable import ISO_9945_Kernel_Environment

    @Suite
    struct `ISO 9945.Kernel.Environment.Error Tests` {

        @Test
        func `a result that is not zero is the current error`() {
            #expect(throws: Never.self) { try ISO.`9945`.Kernel.Environment.check(0) }
            #expect(throws: ISO.`9945`.Kernel.Environment.Error.platform(Error::Error(code: .posix(ENOMEM)))) {
                errno = ENOMEM
                try ISO.`9945`.Kernel.Environment.check(-1)
            }
        }

        @Test
        func `an error says what it holds`() throws {
            let refused = try #require(ISO.`9945`.Kernel.Permission.Error(code: .posix(EPERM)))
            let platform = Error::Error(code: .posix(ENOMEM))

            #expect(ISO.`9945`.Kernel.Environment.Error.permission(refused).description == "permission: \(refused)")
            #expect(ISO.`9945`.Kernel.Environment.Error.platform(platform).description == "\(platform)")
            #expect(ISO.`9945`.Kernel.Environment.Error.invalid(.emptyName).description == "invalid: empty variable name")
            #expect(
                ISO.`9945`.Kernel.Environment.Error.invalid(.nameContainsEquals).description
                    == "invalid: variable name contains '='"
            )
        }
        @Test
        func `the current error keeps a refused permission apart`() {
            errno = EPERM
            let error = ISO.`9945`.Kernel.Environment.Error.current()
            guard case .permission = error else {
                Issue.record("\(error)")
                return
            }
        }
    }
#endif
