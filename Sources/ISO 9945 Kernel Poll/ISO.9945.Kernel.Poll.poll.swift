internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Poll {

    public static func poll(
        _ entries: inout [Entry],
        timeout: Int32
    ) throws(Error::Error) -> Cardinal {
        let count = entries.withUnsafeMutableBufferPointer { buffer in
            unsafe buffer.withMemoryRebound(to: pollfd.self) { descriptors in
                unsafe platformPoll(descriptors.baseAddress, nfds_t(descriptors.count), timeout)
            }
        }
        guard count >= 0 else {
            throw Error::Error.current(operation: "poll")
        }

        return Cardinal(UInt(count))
    }
}

private func platformPoll(
    _ fds: UnsafeMutablePointer<pollfd>?,
    _ nfds: nfds_t,
    _ timeout: Int32
) -> Int32 {
    unsafe ISO_9945_C_Library.poll(fds, nfds, timeout)
}
