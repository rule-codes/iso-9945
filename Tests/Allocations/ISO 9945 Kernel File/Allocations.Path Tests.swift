#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_File
    import Path
    import String
    import Testing
    extension Allocations {
        @Test
        func `a new path allocates its own storage once`() throws {
            let name = ISO.`9945`.Filename(unchecked: "name")
            let base = try Path("/usr")
            let other = try Path("lib")
            Self.record("Path.`Protocol`.init(_:)", expected: 1) {
                do {
                    Benchmark.consume(try Path("/usr/lib"))
                } catch {
                    Issue.record("the counted call threw")
                }
            }
            Self.record("Path.`Protocol`.appending(_: ISO.`9945`.Filename)", expected: 1) {
                Benchmark.consume(base.appending(name))
            }
            Self.record("Path.`Protocol`.appending(_: Swift::String)", expected: 1) {
                do {
                    Benchmark.consume(try base.appending("lib"))
                } catch {
                    Issue.record("the counted call threw")
                }
            }
            Self.record("Path.`Protocol`.appending(_: Other)", expected: 1) {
                Benchmark.consume(base.appending(other) as Path)
            }
            Self.record("Path.`Protocol`./(_:_:)", expected: 1) {
                Benchmark.consume(base / name)
            }
        }

        @Test
        func `the parts of a path allocate the one path they hold`() throws {
            let path = try Path("/usr/local/lib")
            let base = try Path("/usr")
            Self.record("Path.`Protocol`.components", expected: 1) {
                Benchmark.consume(path.components)
            }
            Self.record("Path.`Protocol`.relative(to:)", expected: 1) {
                Benchmark.consume(path.relative(to: base) as Path?)
            }
        }

        @Test
        func `walking the components of a path allocates nothing`() throws {
            let components = ISO.`9945`.Components(try Path("/usr/local/lib"))
            let first = components.startIndex
            let end = components.endIndex
            Self.record("ISO.`9945`.Components.subscript(_:)", expected: 0) {
                Benchmark.consume(components[first])
            }
            Self.record("ISO.`9945`.Components.index(after:)", expected: 0) {
                Benchmark.consume(components.index(after: first))
            }
            Self.record("ISO.`9945`.Components.index(before:)", expected: 0) {
                Benchmark.consume(components.index(before: end))
            }
        }

        @Test
        func `a serialized filename allocates the buffer that holds its bytes`() {
            let name = ISO.`9945`.Filename(unchecked: "name")
            Self.record("ISO.`9945`.Filename.serialize(_:into:)", expected: 1) {
                var bytes: [Byte] = []
                ISO.`9945`.Filename.serialize(name, into: &bytes)
                Benchmark.consume(bytes)
            }
        }
    }
#endif
