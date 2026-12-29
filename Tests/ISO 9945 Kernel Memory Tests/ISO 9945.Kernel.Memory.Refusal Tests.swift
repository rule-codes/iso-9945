#if os(macOS) || os(Linux)
    import Error
    import ISO_9945_C_Library
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_Test_Support
    import Tagged
    import Testing

    @_spi(Syscall) @testable import ISO_9945_Kernel_Memory

    @Suite
    struct `ISO 9945.Kernel.Memory.Refusal Tests` {

        private let page = Memory.Address.Count(Memory.Page.size.underlying.rawValue)

        private let endless = Memory.Address.Count(UInt.max)

        @Test
        func `the allocation granularity is the page size`() throws {
            #expect(try Memory.Allocation.system == .init(_unchecked: Memory.Alignment(Memory.Page.size)))
        }

        @Test
        func `a length of nothing, or past what a call can say, is refused before the call`() throws {
            let region = try Memory.Map.Anonymous.map(length: page)
            defer { try? Memory.Map.unmap(region) }

            for length in [Memory.Address.Count.zero, endless] {
                #expect(throws: Memory.Map.Error.invalid(.length)) { try Memory.Map.Anonymous.map(length: length) }
                #expect(throws: Memory.Map.Error.invalid(.length)) { try Memory.Map.unmap(addr: region.base, length: length) }
                #expect(throws: Memory.Map.Error.invalid(.length)) { try Memory.Map.sync(addr: region.base, length: length) }
                #expect(throws: Memory.Map.Error.invalid(.length)) {
                    try Memory.Map.protect(addr: region.base, length: length, protection: .read)
                }
                Memory.Map.advise(addr: region.base, length: length, advice: .dontNeed)
            }
        }

        #if os(Linux)
            @Test
            func `what the system refuses names the call`() throws {
                let odd = unsafe Memory.Address(try #require(UnsafeRawPointer(bitPattern: 4097)))

                #expect(throws: Memory.Map.Error.self) {
                    try Memory.Map.map(length: page, protection: .read, flags: .init(rawValue: 0))
                }
                #expect(throws: Memory.Map.Error.unmap(.posix(EINVAL))) { try Memory.Map.unmap(addr: odd, length: page) }
                #expect(throws: Memory.Map.Error.sync(.posix(EINVAL))) { try Memory.Map.sync(addr: odd, length: page) }
                #expect(throws: Memory.Map.Error.protect(.posix(EINVAL))) {
                    try Memory.Map.protect(addr: odd, length: page, protection: .read)
                }
            }
        #endif

        @Test
        func `an unmapped region is gone`() async {
            await #expect(processExitsWith: .success) {
                let page = Memory.Address.Count(Memory.Page.size.underlying.rawValue)
                let region = try Memory.Map.Anonymous.map(length: page)
                try Memory.Map.unmap(region)

                #expect(throws: Memory.Map.Error.self) {
                    try Memory.Map.sync(addr: region.base, length: page)
                }
            }
        }

        #if os(Linux)
            @Test
            func `only a shared mapping has its pages taken out of the object behind it`() throws {
                for (sharing, expected) in [(Memory.Map.Sharing.shared, Int32(0)), (.private, -1)] {
                    let region = try Memory.Map.Anonymous.map(length: page, sharing: sharing)
                    defer { try? Memory.Map.unmap(region) }
                    let address = unsafe UnsafeMutableRawPointer(unchecked: region.base)

                    #expect(unsafe madvise(address, Int(page), MADV_REMOVE) == expected)
                }
            }

            @Test
            func `advice that a page is not needed empties it`() throws {
                let region = try Memory.Map.Anonymous.map(length: page)
                defer { try? Memory.Map.unmap(region) }
                let memory = unsafe UnsafeMutableRawPointer(unchecked: region.base)

                unsafe memory.storeBytes(of: 7, as: UInt8.self)
                Memory.Map.advise(addr: region.base, length: page, advice: .dontNeed)
                #expect(unsafe memory.load(as: UInt8.self) == 0)

                unsafe memory.storeBytes(of: 7, as: UInt8.self)
                unsafe Memory.Map.advise(addr: memory, length: page, advice: .dontNeed)
                #expect(unsafe memory.load(as: UInt8.self) == 0)

                unsafe memory.storeBytes(of: 7, as: UInt8.self)
                unsafe Memory.Map.advise(addr: UnsafeRawPointer(memory), length: page, advice: .dontNeed)
                #expect(unsafe memory.load(as: UInt8.self) == 0)
            }

            @Test
            func `a shared object opens as its access and options say`() throws {
                let name = "/iso-9945-options-\(getpid())-\(Int.random(in: 0..<Int.max))"
                try name.withCString { name in
                    defer { _ = unsafe shm_unlink(name) }
                    let made = try unsafe Memory.Shared.shm_open(
                        name: name,
                        access: .init(read: true, write: true),
                        options: [.create, .exclusive]
                    )
                    defer { close(made) }
                    try #require(ftruncate(made, 10) == 0)

                    #expect(throws: Memory.Shared.Error.open(.posix(EEXIST))) {
                        try unsafe Memory.Shared.shm_open(
                            name: name,
                            access: .init(read: true, write: true),
                            options: [.create, .exclusive]
                        )
                    }

                    for (access, mode) in [
                        (Memory.Shared.Access(read: true, write: false), O_RDONLY),
                        (.init(read: false, write: true), O_WRONLY),
                        (.init(read: true, write: true), O_RDWR),
                    ] {
                        let opened = try unsafe Memory.Shared.shm_open(name: name, access: access)
                        #expect(fcntl(opened, F_GETFL) & O_ACCMODE == mode)
                        close(opened)
                    }
                    #expect(lseek(made, 0, SEEK_END) == 10)

                    let emptied = try unsafe Memory.Shared.shm_open(
                        name: name,
                        access: .init(read: true, write: true),
                        options: [.truncate]
                    )
                    close(emptied)
                    #expect(lseek(made, 0, SEEK_END) == 0)

                    try unsafe Memory.Shared.unlink(name: name)
                    #expect(throws: Memory.Shared.Error.unlink(.posix(ENOENT))) { try unsafe Memory.Shared.unlink(name: name) }
                }
            }
        #endif
    }
#endif
