import String

#if Environment
    import Error
    import ISO_9945_Kernel_Test_Support
    import Path
    import Standard_Library_Extensions_Test_Support
    import Tagged
    import Testing

    enum `ISO.9945.Kernel.Environment Tests` {}

    extension `ISO.9945.Kernel.Environment Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.Environment Tests`.Test.Unit {
        @Test
        func `get returns nil for unset variable`() {
            let result = unsafe ISO.`9945`.Kernel.Environment.get("__KERNEL_TEST_UNSET_VAR_12345__")

            let isNil = (result == nil)
            #expect(isNil)
        }

        @Test
        func `get returns value for PATH`() {

            let result = unsafe ISO.`9945`.Kernel.Environment.get("PATH")

            let isNotNil = (result != nil)
            #expect(isNotNil)
        }
    }

    extension `ISO.9945.Kernel.Environment Tests`.Test.Unit {
        #if os(macOS) || os(Linux)
            @Test(.hang)
            func `set then get roundtrips and unset removes`() async {
                await #expect(processExitsWith: .success) {
                    let name = "__ISO9945_ENV_SET_TEST__"
                    try unsafe ISO.`9945`.Kernel.Environment.set(name, to: "value-1")
                    guard let value = unsafe ISO.`9945`.Kernel.Environment.get(name) else {
                        Issue.record("expected the variable to be set")
                        return
                    }
                    #expect(decoded(value.span) == "value-1")

                    try unsafe ISO.`9945`.Kernel.Environment.set(name, to: "value-2")
                    guard let overwritten = unsafe ISO.`9945`.Kernel.Environment.get(name) else {
                        Issue.record("expected the variable to remain set")
                        return
                    }
                    #expect(decoded(overwritten.span) == "value-2")

                    try unsafe ISO.`9945`.Kernel.Environment.unset(name)
                    let removed = unsafe ISO.`9945`.Kernel.Environment.get(name)

                    let isNil = (removed == nil)
                    #expect(isNil)
                }
            }
        #endif

        #if os(macOS) || os(Linux)
            @Test(.hang)
            func `set without overwrite preserves existing value`() async {
                await #expect(processExitsWith: .success) {
                    let name = "__ISO9945_ENV_NO_OVERWRITE_TEST__"
                    try unsafe ISO.`9945`.Kernel.Environment.set(name, to: "original")

                    try unsafe ISO.`9945`.Kernel.Environment.set(name, to: "replacement", existing: .kept)
                    guard let value = unsafe ISO.`9945`.Kernel.Environment.get(name) else {
                        Issue.record("expected the variable to remain set")
                        return
                    }
                    #expect(decoded(value.span) == "original")
                }
            }
        #endif
    }

    extension `ISO.9945.Kernel.Environment Tests`.Test.`Edge Case` {
        @Test
        func `set with empty name throws emptyName`() {
            #expect(throws: ISO.`9945`.Kernel.Environment.Error.invalid(.emptyName)) {
                try unsafe ISO.`9945`.Kernel.Environment.set("", to: "value")
            }
        }

        @Test
        func `set with equals in name throws nameContainsEquals`() {
            #expect(throws: ISO.`9945`.Kernel.Environment.Error.invalid(.nameContainsEquals)) {
                try unsafe ISO.`9945`.Kernel.Environment.set("BAD=NAME", to: "value")
            }
        }

        @Test
        func `unset with empty name throws emptyName`() {
            #expect(throws: ISO.`9945`.Kernel.Environment.Error.invalid(.emptyName)) {
                try unsafe ISO.`9945`.Kernel.Environment.unset("")
            }
        }
    }

    extension `ISO.9945.Kernel.Environment Tests`.Test.Unit {
        #if os(macOS) || os(Linux)
            @Test(.hang)
            func `entries yields the set variable with its value`() async {
                await #expect(processExitsWith: .success) {
                    let name = "__ISO9945_ENV_ENTRIES_TEST__"
                    try unsafe ISO.`9945`.Kernel.Environment.set(name, to: "entries-value")

                    var found = false
                    var entries = ISO.`9945`.Kernel.Environment.entries()
                    while let entry = entries.next() {
                        let entryName = decoded(entry.name)
                        if entryName == name {
                            found = true
                            #expect(decoded(entry.value) == "entries-value")
                        }
                    }
                    #expect(found)
                }
            }
        #endif

        #if os(macOS) || os(Linux)
            @Test(.hang)
            func `abandoned iteration leaves getenv intact`() async {
                await #expect(processExitsWith: .success) {

                    let name = "__ISO9945_ENV_ABANDON_TEST__"
                    try unsafe ISO.`9945`.Kernel.Environment.set(name, to: "abandon-value")

                    var entries = ISO.`9945`.Kernel.Environment.entries()
                    _ = entries.next()

                    guard let value = unsafe ISO.`9945`.Kernel.Environment.get(name) else {
                        Issue.record("abandoned iteration corrupted the environment")
                        return
                    }
                    #expect(decoded(value.span) == "abandon-value")
                }
            }
        #endif
    }

    private func decoded(_ span: Swift::Span<UInt8>) -> Swift::String {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(span.count)
        for index in span.indices {
            bytes.append(span[index])
        }
        return Swift::String(decoding: bytes, as: UTF8.self)
    }
#endif
