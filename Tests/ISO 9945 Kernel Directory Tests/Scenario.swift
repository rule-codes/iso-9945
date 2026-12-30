#if Directory && Environment
    @_spi(Syscall) import ISO_9945
    import ISO_9945_Kernel_Directory
    import ISO_9945_Kernel_Test_Support
    import Path

    enum Scenario {}

    extension Scenario {
        typealias Directory = ISO.`9945`.Kernel.Directory

        static func path<R>(_ text: Swift::String, _ body: (borrowing Path.Borrowed) -> R) throws -> R {
            try Path.scope(text, body)
        }

        static func failure<E: Swift::Error>(
            _ text: Swift::String,
            _ body: (borrowing Path.Borrowed) throws(E) -> Void
        ) throws -> E? {
            try path(text) { path in
                do throws(E) {
                    try body(path)
                    return nil
                } catch {
                    return error
                }
            }
        }

        static func create(_ text: Swift::String) throws -> Directory.Create.Error? {
            try failure(text) { path throws(Directory.Create.Error) in
                try Directory.Create.create(path)
            }
        }

        static func remove(_ text: Swift::String) throws -> Directory.Remove.Error? {
            try failure(text) { path throws(Directory.Remove.Error) in
                try Directory.Remove.remove(path)
            }
        }

        static func scratch(_ body: (Swift::String) throws -> Void) throws {
            let root = KernelIOTest.Temporary.filePath(prefix: "directory")
            _ = try create(root)
            try body(root)
            _ = try remove(root)
        }

        static func names(of text: Swift::String) throws -> [[UInt8]: ISO.`9945`.Kernel.File.Stats.Kind?] {
            var names: [[UInt8]: ISO.`9945`.Kernel.File.Stats.Kind?] = [:]
            var thrown: Directory.Error?
            try path(text) { path in
                do throws(Directory.Error) {
                    let stream = try Directory.open(at: path)
                    while let entry = try stream.next() {
                        names[entry.rawName] = .some(entry.type)
                    }
                } catch {
                    thrown = error
                }
            }
            if let thrown { throw thrown }
            return names
        }

        static func entry(_ name: Swift::String, at root: Swift::String) throws -> Directory.Entry {
            try Path.scope(root) { (path: borrowing Path.Borrowed) throws -> Directory.Entry in
                let stream = try Directory.Stream.unfollowed(at: path)
                while let entry = try stream.next() {
                    if entry.rawName == Scenario.name(name) { return entry }
                }
                throw Directory.Error.notFound
            }
        }

        static func name(_ text: Swift::String) -> [UInt8] {
            Swift::Array(text.utf8) + [0]
        }
    }
#endif
