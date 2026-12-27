internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Thread {

    public static func sleep(_ duration: Swift.Duration) -> Swift.Duration? {
        guard duration > .zero else { return nil }
        var request = timespec(duration)
        var remaining = timespec()
        guard unsafe _nanosleep(&request, &remaining) == -1, errno == EINTR else { return nil }
        return duration - .nanoseconds(max(0, request.nanoseconds &- remaining.nanoseconds))
    }
}

private func _nanosleep(
    _ request: UnsafePointer<timespec>,
    _ remaining: UnsafeMutablePointer<timespec>
) -> Int32 {
    unsafe nanosleep(request, remaining)
}
