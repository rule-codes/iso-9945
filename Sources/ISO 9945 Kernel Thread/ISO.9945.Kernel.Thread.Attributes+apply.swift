#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Thread.Attributes {

    internal func apply(
        to attr: inout pthread_attr_t
    ) throws(ISO.`9945`.Kernel.Thread.Error) {
        if let stack {
            let result = unsafe pthread_attr_setstacksize(&attr, Int(clamping: UInt(stack.size)))
            guard result == 0 else {
                throw .stack(.posix(result))
            }
        }
        if let scheduling {
            let inherit = unsafe pthread_attr_setinheritsched(&attr, Int32(PTHREAD_EXPLICIT_SCHED))
            guard inherit == 0 else {
                throw .scheduling(.posix(inherit))
            }
            try scheduling.policy.apply(to: &attr)
            var parameter = sched_param()
            parameter.sched_priority = scheduling.priority
            let priority = unsafe pthread_attr_setschedparam(&attr, &parameter)
            guard priority == 0 else {
                throw .scheduling(.posix(priority))
            }
        }
    }
}

extension ISO.`9945`.Kernel.Thread.Scheduling.Policy {

    internal func apply(
        to attr: inout pthread_attr_t
    ) throws(ISO.`9945`.Kernel.Thread.Error) {
        let result = unsafe pthread_attr_setschedpolicy(&attr, rawValue)
        guard result == 0 else {
            throw .scheduling(.posix(result))
        }
    }
}
