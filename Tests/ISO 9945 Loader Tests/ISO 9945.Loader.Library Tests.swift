#if Loader
    import ISO_9945
    import ISO_9945_Loader
    import Loader
    import Standard_Library_Extensions_Test_Support
    import Testing

    enum `ISO.9945.Loader.Library Tests` {}

    extension `ISO.9945.Loader.Library Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Loader.Library Tests`.Test.Unit {
        @Test
        func `POSIX.1-2024 dlopen with a null file returns a handle to the global symbol object`() throws {
            let handle = try unsafe ISO.`9945`.Loader.Library.open(path: nil, options: .now)
            try unsafe ISO.`9945`.Loader.Library.close(handle)
        }

        @Test
        func `POSIX.1-2024 dlopen accepts RTLD_LAZY with RTLD_LOCAL`() throws {
            let handle = try unsafe ISO.`9945`.Loader.Library.open(path: nil, options: [.lazy, .local])
            try unsafe ISO.`9945`.Loader.Library.close(handle)
        }
    }

    extension `ISO.9945.Loader.Library Tests`.Test.`Edge Case` {
        @Test
        func `POSIX.1-2024 dlopen of a nonexistent file fails`() {
            #expect {
                try "/nonexistent/iso-9945-loader-test.so".withCString { path in
                    _ = try unsafe ISO.`9945`.Loader.Library.open(path: path)
                }
            } throws: {
                guard case .open(let message) = $0 as? ISO.`9945`.Loader.Error else { return false }
                return `ISO.9945.Loader.Image Tests`.text(message.text).contains("/nonexistent/iso-9945-loader-test.so")
            }
        }

        #if os(Linux)
            @Test(.hang)
            func `closing a library that nothing holds open is an error`() async {
                await #expect(processExitsWith: .success) {
                    let handle = try unsafe ISO.`9945`.Loader.Library.open(path: "libc.so.6")
                    try unsafe ISO.`9945`.Loader.Library.close(handle)
                    #expect { try unsafe ISO.`9945`.Loader.Library.close(handle) } throws: {
                        guard case .close = $0 as? Loader.Error else { return false }
                        return true
                    }
                }
            }
        #endif
    }
#endif
