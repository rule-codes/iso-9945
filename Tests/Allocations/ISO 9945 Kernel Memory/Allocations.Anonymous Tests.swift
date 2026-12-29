#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Memory
    import Memory
    import Testing

    extension Allocations {

        @Test
        func `an anonymous mapping allocates nothing beside its pages`() {
            Self.record("Memory.Map.Anonymous.map(length:protection:sharing:)", expected: 0) {
                do throws(Memory.Map.Error) {
                    let region = try Memory.Map.Anonymous.map(length: 4096)
                    try Memory.Map.unmap(region)
                    Benchmark.consume(true)
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
