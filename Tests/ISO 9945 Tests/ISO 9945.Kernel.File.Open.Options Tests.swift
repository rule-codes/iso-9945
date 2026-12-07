#if File
    import Error
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    enum `ISO.9945.Kernel.File.Open.Options Tests` {}

    extension `ISO.9945.Kernel.File.Open.Options Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `ISO.9945.Kernel.File.Open.Options Tests`.Test.Unit {
        @Test
        func `Options from rawValue`() {
            let options = ISO.`9945`.Kernel.File.Open.Options(rawValue: 1)
            #expect(options.rawValue == 1)
        }
    }

    extension `ISO.9945.Kernel.File.Open.Options Tests`.Test.Unit {
        @Test
        func `create maps to O_CREAT`() {
            #expect(ISO.`9945`.Kernel.File.Open.Options.create.rawValue == O_CREAT)
        }

        @Test
        func `truncate maps to O_TRUNC`() {
            #expect(ISO.`9945`.Kernel.File.Open.Options.truncate.rawValue == O_TRUNC)
        }

        @Test
        func `append maps to O_APPEND`() {
            #expect(ISO.`9945`.Kernel.File.Open.Options.append.rawValue == O_APPEND)
        }

        @Test
        func `exclusive maps to O_EXCL`() {
            #expect(ISO.`9945`.Kernel.File.Open.Options.exclusive.rawValue == O_EXCL)
        }

        @Test
        func `noFollow maps to O_NOFOLLOW`() {
            #expect(ISO.`9945`.Kernel.File.Open.Options.noFollow.rawValue == O_NOFOLLOW)
        }
    }

    extension `ISO.9945.Kernel.File.Open.Options Tests`.Test.Unit {
        @Test
        func `options can be combined`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.create, .truncate]
            #expect(options.contains(.create))
            #expect(options.contains(.truncate))
        }

        @Test
        func `contains check`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.create, .exclusive]
            #expect(options.contains(.create))
            #expect(options.contains(.exclusive))
            #expect(!options.contains(.append))
        }

        @Test
        func `empty options`() {
            let options = ISO.`9945`.Kernel.File.Open.Options()
            #expect(!options.contains(.create))
            #expect(!options.contains(.truncate))
        }

        @Test
        func `union of options`() {
            let a: ISO.`9945`.Kernel.File.Open.Options = [.create]
            let b: ISO.`9945`.Kernel.File.Open.Options = [.truncate]
            let combined = a.union(b)
            #expect(combined.contains(.create))
            #expect(combined.contains(.truncate))
        }

        @Test
        func `intersection of options`() {
            let a: ISO.`9945`.Kernel.File.Open.Options = [.create, .truncate]
            let b: ISO.`9945`.Kernel.File.Open.Options = [.truncate, .append]
            let common = a.intersection(b)
            #expect(!common.contains(.create))
            #expect(common.contains(.truncate))
            #expect(!common.contains(.append))
        }
    }

    extension `ISO.9945.Kernel.File.Open.Options Tests`.Test.Unit {
        @Test
        func `create rawValue contains O_CREAT`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.create]
            #expect(options.rawValue & O_CREAT != 0)
        }

        @Test
        func `truncate rawValue contains O_TRUNC`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.truncate]
            #expect(options.rawValue & O_TRUNC != 0)
        }

        @Test
        func `append rawValue contains O_APPEND`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.append]
            #expect(options.rawValue & O_APPEND != 0)
        }

        @Test
        func `exclusive rawValue contains O_EXCL`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.exclusive]
            #expect(options.rawValue & O_EXCL != 0)
        }

        @Test
        func `noFollow rawValue contains O_NOFOLLOW`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.noFollow]
            #expect(options.rawValue & O_NOFOLLOW != 0)
        }

        @Test
        func `combined options rawValue maps correctly`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.create, .truncate, .exclusive]
            let flags = options.rawValue
            #expect(flags & O_CREAT != 0)
            #expect(flags & O_TRUNC != 0)
            #expect(flags & O_EXCL != 0)
        }

        @Test
        func `empty options have zero rawValue`() {
            let options = ISO.`9945`.Kernel.File.Open.Options()
            #expect(options.rawValue == 0)
        }
    }

    extension `ISO.9945.Kernel.File.Open.Options Tests`.Test.Unit {
        @Test
        func `Options is Sendable`() {
            let options: any Sendable = ISO.`9945`.Kernel.File.Open.Options.create
            #expect(options is ISO.`9945`.Kernel.File.Open.Options)
        }

        @Test
        func `Options is Equatable`() {
            let a: ISO.`9945`.Kernel.File.Open.Options = [.create]
            let b: ISO.`9945`.Kernel.File.Open.Options = [.create]
            let c: ISO.`9945`.Kernel.File.Open.Options = [.truncate]
            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Options is Hashable`() {
            var set = Set<ISO.`9945`.Kernel.File.Open.Options>()
            set.insert([.create])
            set.insert([.truncate])
            set.insert([.create])
            #expect(set.count == 2)
        }
    }

    extension `ISO.9945.Kernel.File.Open.Options Tests`.Test.`Edge Case` {
        @Test
        func `all standard options are distinct`() {
            let options: [ISO.`9945`.Kernel.File.Open.Options] = [
                .create, .truncate, .append, .exclusive, .noFollow,
            ]
            for i in (0..<options.count) {
                for j in ((i + 1)..<options.count) {
                    #expect(options[i].rawValue & options[j].rawValue == 0)
                }
            }
        }

        @Test
        func `common file creation pattern`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.create, .truncate]
            #expect(options.contains(.create))
            #expect(options.contains(.truncate))
        }

        @Test
        func `exclusive create pattern`() {
            let options: ISO.`9945`.Kernel.File.Open.Options = [.create, .exclusive]
            #expect(options.contains(.create))
            #expect(options.contains(.exclusive))
        }
    }
#endif
