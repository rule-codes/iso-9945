extension ISO.`9945`.Kernel.Socket.Address {

    public typealias Length = Tagged<ISO.`9945`.Kernel.Socket.Address, Cardinal>
}

extension Tagged where Tag == ISO.`9945`.Kernel.Socket.Address, Underlying == Cardinal {

    @available(*, deprecated, message: "rewrite: ISO.`9945`.Kernel.Socket.Address.Length(UInt($0))")
    @inlinable
    public init(_ socklen: UInt32) {
        self.init(UInt(socklen))
    }
}
