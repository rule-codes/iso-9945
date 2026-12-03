public import Tagged

extension ISO.`9945`.Kernel {

    public enum Group: Sendable {}
}

extension ISO.`9945`.Kernel.Group {

    public typealias ID = Tagged<ISO.`9945`.Kernel.Group, UInt32>
}

extension Tagged where Tag == ISO.`9945`.Kernel.Group, Underlying == UInt32 {

    public static var root: Self { Self(0) }
}
