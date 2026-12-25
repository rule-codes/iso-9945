#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Identity
    import Testing

    extension Allocations {
        #if os(Linux)
            @Test
            func `a database lookup allocates only inside the C library`() {
                Self.record("ISO.`9945`.Kernel.Group.Database.find(name:)", expected: 2) {
                    do throws(ISO.`9945`.Kernel.Group.Database.Error) {
                        Benchmark.consume(try ISO.`9945`.Kernel.Group.Database.find(name: "root"))
                    } catch {
                        Issue.record(error)
                    }
                }
                Self.record("ISO.`9945`.Kernel.User.Database.find(name:)", expected: 2) {
                    do throws(ISO.`9945`.Kernel.User.Database.Error) {
                        Benchmark.consume(try ISO.`9945`.Kernel.User.Database.find(name: "root"))
                    } catch {
                        Issue.record(error)
                    }
                }
            }

            @Test
            func `a lookup by number allocates only inside the C library`() {
                Self.record("ISO.`9945`.Kernel.Group.Database.find(gid:)", expected: 2) {
                    do throws(ISO.`9945`.Kernel.Group.Database.Error) {
                        Benchmark.consume(try ISO.`9945`.Kernel.Group.Database.find(gid: .init(_unchecked: 0)))
                    } catch {
                        Issue.record(error)
                    }
                }
                Self.record("ISO.`9945`.Kernel.User.Database.find(uid:)", expected: 2) {
                    do throws(ISO.`9945`.Kernel.User.Database.Error) {
                        Benchmark.consume(try ISO.`9945`.Kernel.User.Database.find(uid: .init(_unchecked: 0)))
                    } catch {
                        Issue.record(error)
                    }
                }
            }
        #endif

        @Test
        func `supplementary groups are one allocation, run under setpriv groups 4 and 27`() {
            Self.record("ISO.`9945`.Kernel.Group.Supplementary.get()", expected: 1) {
                do throws(Error::Error) {
                    Benchmark.consume(try ISO.`9945`.Kernel.Group.Supplementary.get())
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
