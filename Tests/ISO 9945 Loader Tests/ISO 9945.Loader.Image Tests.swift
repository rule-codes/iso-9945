#if LoaderVocabulary && (canImport(Darwin) || canImport(Glibc) || canImport(Musl))
    import ISO_9945
    import ISO_9945_Loader
    import Loader
    import String
    import Testing

    enum `ISO.9945.Loader.Image Tests` {}

    extension `ISO.9945.Loader.Image Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Loader.Image Tests`.Test.Unit {
        @Test
        func `POSIX.1-2024 dladdr names the image that holds the calling code`() {
            guard let path = unsafe ISO.`9945`.Loader.Image.path(containing: #dsohandle) else {
                Issue.record("dladdr found no image for this test's own code")
                return
            }
            let span = path.span
            var bytes: [UInt8] = []
            for index in span.indices {
                bytes.append(span[index])
            }
            let text = Swift.String(decoding: bytes, as: UTF8.self)
            #expect(text.contains("Loader Tests") || text.contains("PackageTests"), "\(text)")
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
