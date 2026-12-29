#if Directory && Environment
    @_spi(Syscall) import ISO_9945
    @testable import ISO_9945_Kernel_Directory
    import ISO_9945_C_Library
    import Testing

    @Suite
    struct `ISO.9945.Kernel.Directory.Entry+dirent Tests` {

        @Test
        func `every name of a directory larger than the read buffer is listed whole`() throws {
            try Scenario.scratch { root in
                let names = (0..<600).map { index in
                    let head = "\(index)-"
                    let length = max(head.utf8.count, index % 255 + 1)
                    return head + Swift::String(repeating: "a", count: length - head.utf8.count)
                }
                for name in names {
                    #expect(try Scenario.create(root + "/" + name) == nil)
                }

                let listed = try Scenario.names(of: root)
                #expect(Set(listed.keys) == Set((names + [".", ".."]).map(Scenario.name)))

                for name in names {
                    #expect(try Scenario.remove(root + "/" + name) == nil)
                }
            }
        }

        @Test(
            arguments: [
                (Int(DT_REG), ISO.`9945`.Kernel.File.Stats.Kind.regular), (Int(DT_DIR), .directory), (Int(DT_LNK), .link(.symbolic)),
                (Int(DT_CHR), .device(.character)), (Int(DT_BLK), .device(.block)), (Int(DT_FIFO), .fifo), (Int(DT_SOCK), .socket),
                (Int(DT_UNKNOWN), nil),
            ] as [(Int, ISO.`9945`.Kernel.File.Stats.Kind?)]
        )
        func `the kind of a record is read`(number: Int, kind: ISO.`9945`.Kernel.File.Stats.Kind?) {
            var record = dirent()
            record.d_ino = 42
            record.d_type = UInt8(number)
            record.d_name.0 = 0x61
            record.d_reclen = UInt16(MemoryLayout<dirent>.size)
            let entry = unsafe ISO.`9945`.Kernel.Directory.Entry(record: &record)

            #expect(entry.type == kind)
            #expect(entry.rawName == [0x61, 0])
            #expect(entry.inode == ISO.`9945`.Kernel.Inode(42))
        }

        @Test(arguments: [1, 2, 3, 4, 5, 6, 7, 8, 12, 13, 60, 254, 255])
        func `a record that ends where mapped memory ends is read within the record`(
            count: Int
        ) throws {
            let page = Int(sysconf(Int32(_SC_PAGESIZE)))
            let mapping = unsafe mmap(nil, page * 2, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0)
            let pages = unsafe try #require(mapping)
            try #require(unsafe pages != MAP_FAILED)
            defer { _ = unsafe munmap(pages, page * 2) }
            try #require(unsafe mprotect(pages + page, page, PROT_NONE) == 0)

            let offset = try #require(MemoryLayout<dirent>.offset(of: \.d_name))
            let length = (offset + count + 1 + 7) / 8 * 8
            let record = unsafe pages + page - length
            unsafe record.initializeMemory(as: UInt8.self, repeating: 0, count: length)
            let reclen = try #require(MemoryLayout<dirent>.offset(of: \.d_reclen))
            unsafe record.storeBytes(of: UInt16(length), toByteOffset: reclen, as: UInt16.self)
            unsafe (record + offset).initializeMemory(as: UInt8.self, repeating: 0x61, count: count)

            let entry = unsafe ISO.`9945`.Kernel.Directory.Entry(
                record: record.assumingMemoryBound(to: dirent.self)
            )

            #expect(entry.rawName == Swift::Array(repeating: 0x61, count: count) + [0])
        }
    }
#endif
