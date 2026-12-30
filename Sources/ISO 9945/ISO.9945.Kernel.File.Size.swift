public import Binary

extension ISO.`9945`.Kernel.File {

    public typealias Size = Space::Space.Magnitude<Space>.Value<Int64>
}

extension ISO.`9945`.Kernel.File.Size {

    public static let kilobyte: Self = Self(1024)

    public static let megabyte: Self = Self(1024 * 1024)

    public static let gigabyte: Self = Self(1024 * 1024 * 1024)

    @inlinable
    public static func page(size pageSize: UInt) -> Self? {
        Self(exactly: pageSize)
    }
}

extension ISO.`9945`.Kernel.File.Size {

    @inlinable
    public init?(pages: Cardinal, pageSize: UInt) {
        let count = pages.rawValue
        let (bytes, overflow) = count.multipliedReportingOverflow(by: pageSize)
        guard !overflow else { return nil }
        self.init(exactly: bytes)
    }

    @inlinable
    public init?(exactly value: some BinaryInteger) {
        guard let value = Int64(exactly: value) else { return nil }
        self.init(value)
    }

    @inlinable
    public init?(_ delta: ISO.`9945`.Kernel.File.Delta) {
        guard delta.underlying >= 0 else { return nil }
        self.init(delta.underlying)
    }
}

extension ISO.`9945`.Kernel.File.Size {

    @inlinable
    public var isZero: Bool {
        underlying == 0
    }

    @inlinable
    public var isPositive: Bool {
        underlying > 0
    }
}

extension ISO.`9945`.Kernel.File.Size {

    public func isAligned(to alignment: Memory.Alignment) -> Bool {
        let mask: Int64 = alignment.mask()
        return underlying & mask == 0
    }

    public func alignedDown(to alignment: Memory.Alignment) -> Self {
        let mask: Int64 = alignment.mask()
        return Self(underlying & ~mask)
    }

    public func alignedUp(to alignment: Memory.Alignment) -> Self? {
        let (aligned, overflow) = alignment.align(upReportingOverflow: underlying)
        return overflow ? nil : Self(aligned)
    }
}

extension Int {

    @inlinable
    public init(_ size: ISO.`9945`.Kernel.File.Size) {
        self = Int(size.underlying)
    }
}
