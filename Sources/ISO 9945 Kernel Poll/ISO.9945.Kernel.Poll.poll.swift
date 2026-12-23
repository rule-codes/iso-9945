internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Poll {

    public static func poll(
        _ entries: inout [Entry],
        timeout: Int32
    ) throws(Error::Error) -> Cardinal {
        let count = entries.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return Int32(0) }
            return unsafe base.withMemoryRebound(to: pollfd.self, capacity: buffer.count) {
                pollfdPtr in
                unsafe platformPoll(pollfdPtr, nfds_t(buffer.count), timeout)
            }
        }

        guard count >= 0 else {
            throw Error::Error.current(operation: "poll")
        }

        return Cardinal(UInt(count))
    }
}

private func platformPoll(
    _ fds: UnsafeMutablePointer<pollfd>,
    _ nfds: nfds_t,
    _ timeout: Int32
) -> Int32 {
    unsafe ISO_9945_C_Library.poll(fds, nfds, timeout)
}
