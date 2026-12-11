extension UnsafeMutableRawPointer {

    @inlinable
    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public func advanced(by size: ISO.`9945`.Kernel.File.Size) -> UnsafeMutableRawPointer {
        unsafe advanced(by: Int(size))
    }
}

extension UnsafeRawPointer {

    @inlinable
    @unsafe
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public func advanced(by size: ISO.`9945`.Kernel.File.Size) -> UnsafeRawPointer {
        unsafe advanced(by: Int(size))
    }
}
