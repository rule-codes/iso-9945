public import Tagged

extension ISO.`9945`.Kernel {

    public enum User: Sendable {}
}

extension ISO.`9945`.Kernel.User {

    public typealias ID = Tagged<ISO.`9945`.Kernel.User, UInt32>
}

extension Tagged where Tag == ISO.`9945`.Kernel.User, Underlying == UInt32 {

    public static var root: Self { Self(0) }
}
