#if Environment && File
    import Error
    import ISO_9945_Kernel_Test_Support
    import Path
    import Tagged
    import Testing

    enum `ISO 9945.Kernel.File.IO Tests` {}

    extension `ISO 9945.Kernel.File.IO Tests` {
        @Suite
        struct `File IO Integration Tests` {
            @Test
            func `open and close file`() throws {
                let pathString = KernelIOTest.Temporary.filePath(prefix: "posix-io-test")

                try Path.scope(pathString) { path in

                    let fd = try ISO.`9945`.Kernel.File.Open.open(
                        path: path,
                        mode: .readWrite,
                        permissions: .standard,
                        options: [.create, .truncate]
                    )

                    let fdIsValid = fd.isValid
                    #expect(fdIsValid)

                    try ISO.`9945`.Kernel.Close.close(fd)

                    do {
                        try ISO.`9945`.Kernel.File.Delete.delete(path)
                    } catch {
                    }
                }
            }

            @Test
            func `open nonexistent file throws`() throws {
                let pathString = "/nonexistent/path/that/does/not/exist/file.txt"

                var threwError = false
                do {
                    try Path.scope(pathString) { path in
                        _ = try ISO.`9945`.Kernel.File.Open.open(
                            path: path,
                            mode: .read,
                            permissions: 0,
                            options: []
                        )
                    }
                } catch {
                    threwError = true
                }
                #expect(threwError)
            }

            @Test
            func `write and read data`() throws {
                let pathString = KernelIOTest.Temporary.filePath(prefix: "posix-io-test-rw")
                let testData: [UInt8] = [0x48, 0x65, 0x6C, 0x6C, 0x6F]

                try Path.scope(pathString) { path in

                    let fd = try ISO.`9945`.Kernel.File.Open.open(
                        path: path,
                        mode: .readWrite,
                        permissions: .standard,
                        options: [.create, .truncate]
                    )

                    defer {
                        do {
                            try ISO.`9945`.Kernel.File.Delete.delete(path)
                        } catch {
                        }
                    }

                    let written = try testData.withUnsafeBytes { buffer in
                        try unsafe ISO.`9945`.Kernel.IO.Write.write(fd, from: buffer)
                    }
                    #expect(Int(bitPattern: written) == testData.count)

                    var readBuffer = [UInt8](repeating: 0, count: testData.count)
                    let bytesRead = try readBuffer.withUnsafeMutableBytes { buffer in
                        try unsafe ISO.`9945`.Kernel.IO.Read.pread(fd, into: buffer, at: 0)
                    }

                    #expect(Int(bitPattern: bytesRead) == testData.count)
                    #expect(readBuffer == testData)
                }
            }

            @Test
            func `read returns 0 on EOF`() throws {
                let pathString = KernelIOTest.Temporary.filePath(prefix: "posix-io-test-eof")

                try Path.scope(pathString) { path in

                    let fd = try ISO.`9945`.Kernel.File.Open.open(
                        path: path,
                        mode: .readWrite,
                        permissions: .standard,
                        options: [.create, .truncate]
                    )

                    defer {
                        do {
                            try ISO.`9945`.Kernel.File.Delete.delete(path)
                        } catch {
                        }
                    }

                    var buffer = [UInt8](repeating: 0, count: 100)
                    let bytesRead = try buffer.withUnsafeMutableBytes { buf in
                        try unsafe ISO.`9945`.Kernel.IO.Read.pread(fd, into: buf, at: 0)
                    }

                    #expect(bytesRead == 0)
                }
            }
        }
    }

    extension `ISO 9945.Kernel.File.IO Tests`.`File IO Integration Tests` {
        @Test
        func `close invalid descriptor throws`() {
            var threwError = false
            do {
                try ISO.`9945`.Kernel.Close.close(.invalid)
            } catch {
                threwError = true
            }
            #expect(threwError)
        }

        @Test
        func `read from invalid descriptor throws`() {
            var buffer = [UInt8](repeating: 0, count: 10)
            var threwError = false
            do {
                _ = try buffer.withUnsafeMutableBytes { buf in
                    try unsafe ISO.`9945`.Kernel.IO.Read.read(.invalid, into: buf)
                }
            } catch {
                threwError = true
            }
            #expect(threwError)
        }

        @Test
        func `write to invalid descriptor throws`() {
            let data: [UInt8] = [1, 2, 3]
            var threwError = false
            do {
                _ = try data.withUnsafeBytes { buf in
                    try unsafe ISO.`9945`.Kernel.IO.Write.write(.invalid, from: buf)
                }
            } catch {
                threwError = true
            }
            #expect(threwError)
        }
    }
#endif
