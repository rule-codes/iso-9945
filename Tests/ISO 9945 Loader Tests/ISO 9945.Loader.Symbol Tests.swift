#if Loader
    import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Loader
    import Loader
    import Testing

    enum `ISO.9945.Loader.Symbol Tests` {}

    extension `ISO.9945.Loader.Symbol Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Loader.Symbol Tests`.Test.Unit {
        @Test
        func `a symbol of the C library is found through the global symbol object`() throws {
            let library = try unsafe ISO.`9945`.Loader.Library.open(path: nil, options: .now)
            let first = try unsafe Loader.Symbol.lookup(name: "getpid", handle: library.rawValue)
            #expect(try unsafe Loader.Symbol.lookup(name: "getpid", handle: library.rawValue) == first)
            try unsafe ISO.`9945`.Loader.Library.close(library)
        }
    }

    extension `ISO.9945.Loader.Symbol Tests`.Test.`Edge Case` {
        @Test
        func `an error of an earlier call is not taken for one of the lookup`() throws {
            let library = try unsafe ISO.`9945`.Loader.Library.open(path: nil, options: .now)
            #expect(unsafe dlopen("/nonexistent/iso-9945-loader-test.so", RTLD_NOW) == nil)
            _ = try unsafe Loader.Symbol.lookup(name: "getpid", handle: library.rawValue)
            try unsafe ISO.`9945`.Loader.Library.close(library)
        }

        @Test
        func `a name no image defines is a symbol error`() throws {
            let library = try unsafe ISO.`9945`.Loader.Library.open(path: nil, options: .now)
            #expect(throws: Loader.Error.self) {
                _ = try unsafe Loader.Symbol.lookup(name: "iso_9945_no_such_symbol", handle: library.rawValue)
            }
            try unsafe ISO.`9945`.Loader.Library.close(library)
        }

        #if canImport(Glibc)
            @Test
            func `a symbol whose value is null is a symbol error`() throws {
                let library = try unsafe ISO.`9945`.Loader.Library.open(path: "libc.so.6")
                #expect {
                    _ = try unsafe Loader.Symbol.lookup(name: "GLIBC_2.17", handle: library.rawValue)
                } throws: {
                    guard case .symbol = $0 as? Loader.Error else { return false }
                    return "\($0)".contains("symbol resolved to NULL")
                }
                try unsafe ISO.`9945`.Loader.Library.close(library)
            }
        #endif
    }
#endif
