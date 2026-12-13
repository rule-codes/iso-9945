#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel {

    public enum Thread {}
}

extension ISO.`9945`.Kernel.Thread {

    public static func create(
        _ attributes: ISO.`9945`.Kernel.Thread.Attributes = ISO.`9945`.Kernel.Thread.Attributes(),
        _ body: @escaping @Sendable () -> Void
    ) throws(ISO.`9945`.Kernel.Thread.Error) -> ISO.`9945`.Kernel.Thread.Handle {
        var attr = pthread_attr_t()
        let initialized = unsafe pthread_attr_init(&attr)
        guard initialized == 0 else {
            throw .attributes(.posix(initialized))
        }
        defer { _ = unsafe pthread_attr_destroy(&attr) }
        try attributes.apply(to: &attr)

        let context = UnsafeMutablePointer<(@Sendable () -> Void)>.allocate(capacity: 1)
        unsafe context.initialize(to: body)

        #if canImport(Darwin)
            var thread: pthread_t?

            let result = unsafe pthread_create(
                &thread,
                &attr,
                { ctx in
                    let bodyPtr = unsafe ctx.assumingMemoryBound(to: (@Sendable () -> Void).self)
                    let work = unsafe bodyPtr.move()
                    unsafe bodyPtr.deallocate()
                    work()
                    return nil
                },
                context
            )

            guard result == 0, let thread = unsafe thread else {
                unsafe context.deinitialize(count: 1)
                unsafe context.deallocate()
                throw .create(.posix(result))
            }

            return unsafe ISO.`9945`.Kernel.Thread.Handle(rawValue: thread)

        #elseif canImport(Musl)
            var thread: pthread_t?

            let result = unsafe pthread_create(
                &thread,
                &attr,
                { ctx in
                    guard let ctx = unsafe ctx else { return nil }
                    let bodyPtr = unsafe ctx.assumingMemoryBound(to: (@Sendable () -> Void).self)
                    let work = unsafe bodyPtr.move()
                    unsafe bodyPtr.deallocate()
                    work()
                    return nil
                },
                context
            )

            guard result == 0, let thread = unsafe thread else {
                unsafe context.deinitialize(count: 1)
                unsafe context.deallocate()
                throw .create(.posix(result))
            }

            return unsafe ISO.`9945`.Kernel.Thread.Handle(rawValue: thread)

        #else

            var thread: pthread_t = 0

            let result = unsafe pthread_create(
                &thread,
                &attr,
                { ctx in
                    guard let ctx = unsafe ctx else { return nil }
                    let bodyPtr = unsafe ctx.assumingMemoryBound(to: (@Sendable () -> Void).self)
                    let work = unsafe bodyPtr.move()
                    unsafe bodyPtr.deallocate()
                    work()
                    return nil
                },
                unsafe context
            )

            guard result == 0 else {
                unsafe context.deinitialize(count: 1)
                unsafe context.deallocate()
                throw .create(.posix(result))
            }

            return ISO.`9945`.Kernel.Thread.Handle(rawValue: thread)
        #endif
    }
}

extension ISO.`9945`.Kernel.Thread {

    public static func yield() {
        let result = sched_yield()
        #if DEBUG
            precondition(result == 0, "sched_yield() failed with errno \(errno)")
        #endif
    }
}
