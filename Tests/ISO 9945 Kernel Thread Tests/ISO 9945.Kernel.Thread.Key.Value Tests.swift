#if os(Linux)
    import ISO_9945_Kernel_Thread
    import Testing

    @Suite
    struct `ISO 9945.Kernel.Thread.Key.Value Tests` {
        @Test
        func `a key with a destructor holds a value on this thread`() throws {
            let key = try unsafe ISO.`9945`.Kernel.Thread.Key(destructor: { _ in })
            var number = 1
            try withUnsafeMutablePointer(to: &number) { pointer in
                try unsafe key.setValue(UnsafeMutableRawPointer(pointer))
                let held = unsafe key.value == UnsafeMutableRawPointer(pointer)
                #expect(held)
                try unsafe key.setValue(nil)
            }
            let empty = unsafe key.value == nil
            #expect(empty)
            ISO.`9945`.Kernel.Thread.yield()
        }
    }
#endif
