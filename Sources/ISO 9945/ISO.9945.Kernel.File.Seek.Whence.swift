extension ISO.`9945`.Kernel.File.Seek {

    public struct Whence: RawRepresentable, Sendable, Hashable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
    }
}

extension Int32 {

    @inlinable
    public init(_ whence: ISO.`9945`.Kernel.File.Seek.Whence) {
        self = whence.rawValue
    }
}
