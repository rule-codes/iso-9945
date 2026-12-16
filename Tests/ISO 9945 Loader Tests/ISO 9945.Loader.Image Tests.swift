#if LoaderVocabulary && (canImport(Darwin) || canImport(Glibc) || canImport(Musl))
    import ISO_9945
    import ISO_9945_Loader
    import Loader
    import String
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    enum `ISO.9945.Loader.Image Tests` {}

    extension `ISO.9945.Loader.Image Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Loader.Image Tests` {
        static func text(_ path: borrowing String::String) -> Swift.String {
            let span = path.span
            var bytes: [UInt8] = []
            for index in span.indices {
                bytes.append(span[index])
            }
            return Swift.String(decoding: bytes, as: UTF8.self)
        }

        static func own() -> UnsafeRawPointer {
            unsafe unsafeBitCast(Test.self as Any.Type, to: UnsafeRawPointer.self)
        }

        static func library() -> UnsafeRawPointer? {
            guard let global = unsafe dlopen(nil, RTLD_NOW) else { return nil }
            return unsafe dlsym(global, "strlen").map { UnsafeRawPointer($0) }
        }
    }

    extension `ISO.9945.Loader.Image Tests`.Test.Unit {
        @Test
        func `POSIX.1-2024 dladdr names the image that holds the calling code`() {
            guard
                let handle = unsafe ISO.`9945`.Loader.Image.path(containing: #dsohandle),
                let metadata = unsafe ISO.`9945`.Loader.Image.path(containing: `ISO.9945.Loader.Image Tests`.own())
            else {
                Issue.record("dladdr found no image for this test's own code")
                return
            }
            let text = `ISO.9945.Loader.Image Tests`.text(handle)
            #expect(!text.isEmpty)
            #expect(text == `ISO.9945.Loader.Image Tests`.text(metadata))
        }

        @Test
        func `POSIX.1-2024 dladdr names another image for an address in the C library`() {
            guard
                let address = unsafe `ISO.9945.Loader.Image Tests`.library(),
                let library = unsafe ISO.`9945`.Loader.Image.path(containing: address),
                let own = unsafe ISO.`9945`.Loader.Image.path(containing: #dsohandle)
            else {
                Issue.record("dladdr found no image for strlen or for this test's own code")
                return
            }
            #expect(`ISO.9945.Loader.Image Tests`.text(library) != `ISO.9945.Loader.Image Tests`.text(own))
        }
    }

    extension `ISO.9945.Loader.Image Tests`.Test.`Edge Case` {
        @Test
        func `POSIX.1-2024 dladdr of an address that no image holds gives nil`() {
            guard let address = unsafe UnsafeRawPointer(bitPattern: 0x10) else {
                Issue.record("no pointer at 0x10")
                return
            }
            let found = unsafe ISO.`9945`.Loader.Image.path(containing: address) != nil
            #expect(!found)
        }
    }
#endif
