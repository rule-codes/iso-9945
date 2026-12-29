#if Environment
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Test_Support
    import Testing

    @testable import ISO_9945_Kernel_Environment

    @Suite
    struct `ISO 9945.Kernel.Environment.Entries Tests` {

        private typealias Environment = ISO.`9945`.Kernel.Environment

        @Test
        func `an environment without an array has no entries`() {
            var entries = Environment.entries()
            let isEmpty = unsafe entries.next(in: nil) == nil

            #expect(isEmpty)
        }

        @Test
        func `an entry ends its name at the first equals sign, and one without any is passed over`() {
            #expect(unsafe listed(["A=1", "broken", "", "B==", "=C", "D="]) == ["A|1", "B|=", "|C", "D|"])
        }

        @Test
        func `any number of entries without an equals sign is passed over`() {
            #expect(unsafe listed(Array(repeating: "broken", count: 200_000) + ["A=1"]) == ["A|1"])
        }

        @unsafe
        private func listed(_ texts: [Swift::String]) -> [Swift::String] {
            var array: [UnsafeMutablePointer<CChar>?] = unsafe texts.map { unsafe strdup($0) } + [nil]
            defer { for unsafe text in unsafe array { unsafe free(text) } }

            return array.withUnsafeMutableBufferPointer { buffer in
                var found: [Swift::String] = []
                var entries = Environment.entries()
                while let entry = unsafe entries.next(in: buffer.baseAddress) {
                    #expect(entry.nameLength == entry.name.count)
                    #expect(entry.valueLength == entry.value.count)
                    found.append(text(entry.name) + "|" + text(entry.value))
                }
                return found
            }
        }

        private func text(_ span: Swift::Span<UInt8>) -> Swift::String {
            Swift::String(decoding: span.indices.map { span[$0] }, as: UTF8.self)
        }
    }
#endif
