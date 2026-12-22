#if canImport(Darwin) || canImport(Glibc) || canImport(Musl)

    import Testing
    import Tagged

    import Path
    import Error
    import ISO_9945_Kernel_Test_Support

    extension ISO.`9945`.Kernel.Signal.Error {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension ISO.`9945`.Kernel.Signal.Error.Test.Unit {
        @Test
        func `interrupted case exists`() {
            let error = ISO.`9945`.Kernel.Signal.Error.interrupted
            if case .interrupted = error {

            } else {
                Issue.record("Expected .interrupted case")
            }
        }

        @Test
        func `Signal.Error conforms to Swift.Error`() {
            let error: any Swift::Error = ISO.`9945`.Kernel.Signal.Error.interrupted
            #expect(error is ISO.`9945`.Kernel.Signal.Error)
        }

        @Test
        func `Signal.Error is Sendable`() {
            let error: any Sendable = ISO.`9945`.Kernel.Signal.Error.interrupted
            #expect(error is ISO.`9945`.Kernel.Signal.Error)
        }

        @Test
        func `Signal.Error is Equatable`() {
            let a = ISO.`9945`.Kernel.Signal.Error.interrupted
            let b = ISO.`9945`.Kernel.Signal.Error.interrupted

            #expect(a == b)
        }

        @Test
        func `Signal.Error is Hashable`() {
            var set = Set<ISO.`9945`.Kernel.Signal.Error>()
            set.insert(.interrupted)
            set.insert(.interrupted)

            #expect(set.count == 1)
            #expect(set.contains(.interrupted))
        }

        @Test
        func `description returns meaningful string`() {
            let error = ISO.`9945`.Kernel.Signal.Error.interrupted
            #expect(error.description == "interrupted by signal")
        }

        @Test
        func `CustomStringConvertible conformance`() {
            let error = ISO.`9945`.Kernel.Signal.Error.interrupted
            let description = Swift::String(describing: error)
            #expect(!description.isEmpty)
            #expect(description.contains("interrupt"))
        }
    }

    extension ISO.`9945`.Kernel.Signal.Error.Test {
        @Suite struct `Signal Error Codes` {
            @Test
            func `only EINTR maps to an error without an operation`() {
                #expect(ISO.`9945`.Kernel.Signal.Error(code: .posix(4)) == .interrupted)
                #expect(ISO.`9945`.Kernel.Signal.Error(code: .posix(22)) == nil)
            }

            @Test
            func `an operation error gives back its code`() {
                #expect(ISO.`9945`.Kernel.Signal.Error.send(.posix(1)).code == .posix(1))
                #expect(ISO.`9945`.Kernel.Signal.Error.set(.posix(22)).code == .posix(22))
                #expect(ISO.`9945`.Kernel.Signal.Error.interrupted.code == nil)
            }

            @Test
            func `the code decides the meaning`() {
                #expect(ISO.`9945`.Kernel.Signal.Error.send(.posix(22)).semantic == .invalidSignal)
                #expect(ISO.`9945`.Kernel.Signal.Error.send(.posix(1)).semantic == .noPermission)
                #expect(ISO.`9945`.Kernel.Signal.Error.send(.posix(3)).semantic == .noSuchProcess)
                #expect(ISO.`9945`.Kernel.Signal.Error.mask(.posix(4)).semantic == .interrupted)
                #expect(ISO.`9945`.Kernel.Signal.Error.interrupted.semantic == .interrupted)
                #expect(ISO.`9945`.Kernel.Signal.Error.action(.posix(5)).semantic == nil)
                #expect(ISO.`9945`.Kernel.Signal.Error.action(.posix(4)).isInterrupted)
                #expect(ISO.`9945`.Kernel.Signal.Error.interrupted.isInterrupted)
                #expect(!ISO.`9945`.Kernel.Signal.Error.action(.posix(5)).isInterrupted)
            }
        }
    }

#endif
