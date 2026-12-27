#if os(Linux)
    import Glibc
    @_spi(Syscall) import ISO_9945
    @_spi(Syscall) @testable import ISO_9945_Kernel_Memory
    import ISO_9945_Kernel_Test_Support
    import Memory
    import Testing

    @Suite
    struct `ISO 9945.Memory.Mapping Tests` {
        @Test
        func `an anonymous mapping takes advice and is unmapped`() throws {
            let length: Memory.Address.Count = 4096
            let address = try Memory.Map.map(
                length: length,
                protection: [.read, .write],
                fd: -1,
                flags: .private | .anonymous
            )
            Memory.Map.advise(addr: address, length: length, advice: .sequential)
            let pointer = unsafe UnsafeMutableRawPointer(unchecked: address)
            unsafe Memory.Map.advise(addr: pointer, length: length, advice: .normal)
            unsafe Memory.Map.advise(addr: UnsafeRawPointer(pointer), length: length, advice: .random)
            try Memory.Map.unmap(addr: address, length: length)
        }

        @Test
        func `a shared object is made, mapped and removed`() throws {
            let name = "/iso-9945-test-\(getpid())-\(Int.random(in: 0..<Int.max))"
            try name.withCString { cName in
                defer { try? unsafe Memory.Shared.unlink(name: cName) }
                let descriptor = try unsafe Memory.Shared.open(
                    name: cName,
                    access: .init(read: true, write: true),
                    options: [.create]
                )
                try #require(ftruncate(descriptor._rawValue, 4096) == 0)
                let address = try Memory.Map.map(
                    length: 4096,
                    protection: [.read],
                    descriptor: descriptor,
                    flags: .shared
                )
                try Memory.Map.unmap(addr: address, length: 4096)
            }
            #expect(throws: (any Swift.Error).self) {
                try name.withCString { cName in
                    _ = try unsafe Memory.Shared.open(name: cName, access: .init(read: true, write: false))
                }
            }
        }
    }
#endif
